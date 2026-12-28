import 'dart:async';

import 'stored_texts_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/ids.dart';
import '../drift/drift_note_actions_repository.dart';
import '../drift/drift_notes_repository.dart';
import '../fake/fake_note_actions_repository.dart';
import '../repositories/note_actions_repository.dart';
import '../fake/fake_notes_repository.dart';
import 'database_providers.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'note_lock_providers.dart';
import 'workspace_peers.dart';
import '../models/note.dart';
import '../repositories/notes_repository.dart';
import '../search/note_bodies.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    // Ở không gian chung, người viết là thành viên trên máy chủ.
    final shared = ref.watch(cloudAdminUidProvider) != null && ref.watch(currentWorkspaceIdProvider) != localWorkspaceId;
    return DriftNotesRepository(ref.watch(appDatabaseProvider), meId: ref.watch(currentUserIdProvider), peers: !shared
        ? null
        : (ids) {
            unawaited(ref.read(workspacePeersProvider.notifier).need(ids)); // ngầm; có tên thì danh sách tự đọc lại
            final known = ref.read(workspacePeersProvider);
            return (members: known.members, gone: known.asked.difference(known.members.keys.toSet()));
          });
  }
  return ref.watch(fakeNotesStoreProvider);
});

/// Kho ghi chú giả dùng chung cho danh sách và thao tác (chỉ debug/test).
final fakeNotesStoreProvider = Provider<FakeNotesStore>((_) => FakeNotesStore());

/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng bấm "Thử lại".
/// `dependencies` để ProviderScope lồng nhau (kịch bản debug) ghi đè được repository.
final notesProvider = FutureProvider.autoDispose<NotesSnapshot>(
  (ref) async {
    // Ghi vào DB cục bộ hay kéo từ máy chủ → đọc lại NGẦM: `invalidateSelf` giữ dữ liệu đang có (refresh), còn `watch` coi là tải mới và màn nháy khung xương.
    ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
    ref.listen(workspacePeersProvider, (_, _) => ref.invalidateSelf()); // vừa biết tên người viết ở không gian chung
    final snap = await ref.watch(notesRepositoryProvider).loadNotes();
    final locks = ref.watch(noteLockSettingsProvider);
    if (locks.isEmpty) return snap;
    // Ghi chú khóa: đánh dấu và (mặc định) ẩn xem trước nên danh sách, tìm kiếm không lộ nội dung; tiêu đề vẫn hiện.
    return NotesSnapshot(notes: [for (final n in snap.notes) locks[n.id]?.enabled == true ? n.copyWith(locked: true, preview: locks[n.id]!.hidePreview ? '' : null, hasChecklist: locks[n.id]!.hidePreview ? false : null) : n]);
  },
  retry: (_, _) => null,
  dependencies: [notesRepositoryProvider],
);

/// Toàn văn ghi chú còn hoạt động của không gian đang mở. Chỉ màn Tìm kiếm dùng (danh sách Ghi chú không nạp); dữ liệu giả thì rỗng.
final noteBodiesProvider = FutureProvider.autoDispose<NoteBodies>(
  (ref) async {
    ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
    if (!ref.watch(useLocalDataProvider)) return NoteBodies(const {});
    final records = await ref.watch(appDatabaseProvider).notes.listActive();
    return loadNoteBodies({for (final r in records) r.id: noteBodyText(r.doc)});
  },
  retry: (_, _) => null,
);

/// Thao tác trên ghi chú (ghim, chuyển thư mục, gắn thẻ, nhân đôi, xóa). Release dùng Drift; debug/test dùng bản giả trên cùng kho với danh sách.
final noteActionsRepositoryProvider = Provider<NoteActionsRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    return DriftNoteActionsRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now().toUtc(), actorId: () => ref.read(currentUserIdProvider), newId: newUuid, outbox: ref.watch(outboxRecorderProvider), texts: () => ref.read(storedTextsProvider));
  }
  return FakeNoteActionsRepository(ref.watch(fakeNotesStoreProvider));
});
