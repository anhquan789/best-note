import 'dart:async';
import 'dart:io' show Directory;

import 'package:flutter/foundation.dart' show TargetPlatform, compute, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;

import '../../core/router/guards.dart' show sessionProvider;
import '../export/export_job.dart';
import '../export/export_leftovers.dart';
import '../export/import_limits.dart';
import '../export/json_export.dart';
import '../export/note_export.dart';
import '../export/local_note_file_sink.dart';
import '../export/note_file_sink.dart';
import '../export/share_plus_gateway.dart';
import '../export/workspace_archive.dart';
import '../fake/fake_note_file_sink.dart';
import 'database_providers.dart';
import 'note_lock_providers.dart';
import '../../core/state/app_state.dart' show clockProvider, viewerTzProvider;
import 'reminder_providers.dart' show releaseModeProvider;
import 'workspace_admin_providers.dart';

/// Bảng chia sẻ tệp của hệ điều hành (`share_plus`); test ghi đè bằng cổng giả.
final fileShareGatewayProvider = Provider<FileShareGateway>((ref) => SharePlusGateway());

/// Thư mục tạm để ghi tệp xuất trước khi chia sẻ (plugin `path_provider`); test ghi đè bằng thư mục thật của máy chạy test.
final exportTempDirProvider = Provider<TempDirProvider>((_) => getTemporaryDirectory);

/// Nơi chia sẻ tệp xuất: release dùng bản thật (ghi tệp tạm rồi mở bảng chia sẻ/lưu), debug/test dùng bản giả.
final noteFileSinkProvider = Provider<NoteFileSink?>((ref) => ref.watch(releaseModeProvider) ? LocalNoteFileSink(ref.watch(fileShareGatewayProvider), tempDir: ref.watch(exportTempDirProvider)) : FakeNoteFileSink());

/// Thư mục tạm của hệ thống: nơi app tự ghi tệp được chọn mà không nằm trên đĩa (`pick_*`) và nơi bộ chọn iOS chép vào; test ghi đè.
final pickerSpoolDirProvider = Provider<TempDirProvider>((_) => () async => Directory.systemTemp);

/// Dọn tệp xuất còn sót (Q331): lúc mở app, và mỗi khi phiên chuyển sang đã thoát (đăng xuất, xóa tài khoản, hết phiên). Chỉ trên bản phát
/// hành của Android/iOS: ở đó thư mục tạm là của riêng app, còn máy để bàn thì chung với chương trình khác.
final exportCleanupProvider = Provider<void>((ref) {
  if (!ref.watch(releaseModeProvider) || kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) return;
  final tempDir = ref.watch(exportTempDirProvider);
  final spoolDir = ref.watch(pickerSpoolDirProvider);
  // Vừa chia sẻ xong mà app bị hệ thống tắt rồi mở lại: app nhận có thể chưa đọc xong, để lần mở sau dọn.
  unawaited(cleanExportLeftovers(tempDir, keepCopiesFor: const Duration(hours: 1)));
  unawaited(cleanPickerLeftovers(tempDir, spoolDir)); // bản chép của tệp đã chọn (Q334)
  ref.listen(sessionProvider.select((s) => s.signedIn), (prev, next) {
    if (prev != true || next) return;
    unawaited(cleanExportLeftovers(tempDir));
    unawaited(cleanPickerLeftovers(tempDir, spoolDir));
  });
});

/// Tạo tệp zip xuất không gian đang mở từ DB trên máy. Ghi chú khóa + ẩn xem trước bị che nội dung. Ghi đè được trong test.
typedef WorkspaceArchiveRunner = Future<ExportedNote> Function(ExportInclude include, ExportFormat format);

/// Chạy việc nặng của màn xuất ở isolate khác (Q352). Ghi đè được trong test.
typedef ExportOffload = Future<R> Function<M, R>(R Function(M) job, M message);

final exportOffloadProvider = Provider<ExportOffload>((ref) => <M, R>(R Function(M) job, M message) => compute(job, message));

/// Đọc dữ liệu cần xuất MỘT lần và gom phần phụ thuộc Riverpod; phần còn lại là việc thuần ([ExportJob]).
Future<({ExportJob job, String name, DateTime now})> _loadExport(Ref ref, ExportInclude include, ExportFormat format) async {
  final now = ref.read(clockProvider)();
  final name = ref.read(currentWorkspaceProvider)?.name ?? 'Không gian';
  final data = await exportWorkspace(ref.read(appDatabaseProvider), workspaceName: name, now: now);
  final hidden = {for (final e in ref.read(noteLockSettingsProvider).entries) if (e.value.hidesContent) e.key};
  return (job: (data: data, include: include, format: format, hidden: hidden), name: name, now: now);
}

Future<R> _run<R>(Ref ref, R Function(ExportJob) work, ExportJob job) async => isLargeExport(job.data) ? ref.read(exportOffloadProvider)(work, job) : work(job);

/// Ước tính dung lượng và kiểm giới hạn nhập của một lựa chọn. Hai nơi hỏi cùng lúc thì dùng chung một lượt đọc DB (Q352); xong rồi
/// thì quên, lần hỏi sau đọc lại.
final _exportAnalysisProvider = Provider<Future<ExportAnalysis> Function(ExportInclude, ExportFormat)>((ref) {
  final running = <Object, Future<ExportAnalysis>>{};
  return (include, format) {
    final key = (ref.read(appDatabaseProvider), include.notes, include.events, format);
    final current = running[key];
    if (current != null) return current;
    final next = _loadExport(ref, include, format).then((x) => _run(ref, analyzeExport, x.job));
    running[key] = next;
    void forget(Object? _) => running.remove(key);
    next.then(forget, onError: forget);
    return next;
  };
});

/// Ước tính dung lượng tệp xuất theo lựa chọn và định dạng (dựng gói trong bộ nhớ rồi cộng kích thước các tệp; chưa nén nên là cận trên).
/// Ghi chú khóa + ẩn xem trước được che như khi xuất thật. Ghi đè được trong test.
typedef WorkspaceSizeEstimator = Future<int> Function(ExportInclude include, ExportFormat format);

final workspaceExportSizeProvider = Provider<WorkspaceSizeEstimator>((ref) {
  final analyze = ref.watch(_exportAnalysisProvider);
  return (include, format) async => (await analyze(include, format)).bytes;
});

/// Phần nào của gói sắp xuất mà bộ nhập không nhận (Q345). Ghi đè được trong test.
typedef WorkspaceLimitChecker = Future<List<ImportLimitIssue>> Function(ExportInclude include, ExportFormat format);

final workspaceImportLimitsProvider = Provider<WorkspaceLimitChecker>((ref) {
  final analyze = ref.watch(_exportAnalysisProvider);
  return (include, format) async => (await analyze(include, format)).issues;
});

final workspaceArchiveRunnerProvider = Provider<WorkspaceArchiveRunner>((ref) => (include, format) async {
      final x = await _loadExport(ref, include, format);
      final bytes = await _run(ref, zipExport, x.job);
      return ExportedNote(fileName: archiveName(x.name, x.now, zone: ref.read(viewerTzProvider)), bytes: bytes, mimeType: 'application/zip');
    });
