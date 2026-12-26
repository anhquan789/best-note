import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;

import '../export/json_export.dart';
import '../export/note_export.dart';
import '../export/local_note_file_sink.dart';
import '../export/note_file_sink.dart';
import '../export/share_plus_gateway.dart';
import '../export/workspace_archive.dart';
import '../export/zip_store.dart';
import '../fake/fake_note_file_sink.dart';
import 'database_providers.dart';
import 'note_lock_providers.dart';
import '../../core/state/app_state.dart' show clockProvider;
import 'reminder_providers.dart' show releaseModeProvider;
import 'workspace_admin_providers.dart';

/// Bảng chia sẻ tệp của hệ điều hành (`share_plus`); test ghi đè bằng cổng giả.
final fileShareGatewayProvider = Provider<FileShareGateway>((ref) => SharePlusGateway());

/// Thư mục tạm để ghi tệp xuất trước khi chia sẻ (plugin `path_provider`); test ghi đè bằng thư mục thật của máy chạy test.
final exportTempDirProvider = Provider<TempDirProvider>((_) => getTemporaryDirectory);

/// Nơi chia sẻ tệp xuất: release dùng bản thật (ghi tệp tạm rồi mở bảng chia sẻ/lưu), debug/test dùng bản giả.
final noteFileSinkProvider = Provider<NoteFileSink?>((ref) => ref.watch(releaseModeProvider) ? LocalNoteFileSink(ref.watch(fileShareGatewayProvider), tempDir: ref.watch(exportTempDirProvider)) : FakeNoteFileSink());

/// Tạo tệp zip xuất không gian đang mở từ DB trên máy. Ghi chú khóa + ẩn xem trước bị che nội dung. Ghi đè được trong test.
typedef WorkspaceArchiveRunner = Future<ExportedNote> Function(ExportInclude include, ExportFormat format);

/// Ước tính dung lượng tệp xuất theo lựa chọn và định dạng (dựng gói trong bộ nhớ rồi cộng kích thước các tệp; chưa nén nên là cận trên).
/// Ghi chú khóa + ẩn xem trước được che như khi xuất thật. Ghi đè được trong test.
typedef WorkspaceSizeEstimator = Future<int> Function(ExportInclude include, ExportFormat format);

final workspaceExportSizeProvider = Provider<WorkspaceSizeEstimator>((ref) => (include, format) async {
      final now = ref.read(clockProvider)();
      final name = ref.read(currentWorkspaceProvider)?.name ?? 'Không gian';
      final data = await exportWorkspace(ref.read(appDatabaseProvider), workspaceName: name, now: now);
      final hidden = {for (final e in ref.read(noteLockSettingsProvider).entries) if (e.value.hidesContent) e.key};
      return estimateArchiveBytes(buildArchive(data, include: include, format: format, hiddenNoteIds: hidden));
    });

final workspaceArchiveRunnerProvider = Provider<WorkspaceArchiveRunner>((ref) => (include, format) async {
      final now = ref.read(clockProvider)();
      final name = ref.read(currentWorkspaceProvider)?.name ?? 'Không gian';
      final data = await exportWorkspace(ref.read(appDatabaseProvider), workspaceName: name, now: now);
      final hidden = {for (final e in ref.read(noteLockSettingsProvider).entries) if (e.value.hidesContent) e.key};
      final files = buildArchive(data, include: include, format: format, hiddenNoteIds: hidden);
      return ExportedNote(fileName: archiveName(name, now), bytes: zipStore(files), mimeType: 'application/zip');
    });
