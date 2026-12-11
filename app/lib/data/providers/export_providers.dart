import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../export/json_export.dart';
import '../export/note_export.dart';
import '../export/note_file_sink.dart';
import '../export/workspace_archive.dart';
import '../export/zip_store.dart';
import '../fake/fake_note_file_sink.dart';
import 'database_providers.dart';
import 'note_lock_providers.dart';
import '../../core/state/app_state.dart' show clockProvider;
import 'reminder_providers.dart' show releaseModeProvider;
import 'workspace_admin_providers.dart';

/// Nơi chia sẻ tệp xuất. Bản release chưa có bản thật (TODO `share_plus`) nên null: giao diện báo "chưa khả dụng" thay vì dùng bản giả.
final noteFileSinkProvider = Provider<NoteFileSink?>((ref) => ref.watch(releaseModeProvider) ? null : FakeNoteFileSink());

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
