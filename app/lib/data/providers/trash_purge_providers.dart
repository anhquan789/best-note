import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../drift/drift_trash_repository.dart';
import '../models/note.dart' show TrashedNote;
import 'attachments_providers.dart' show localFileRemoverProvider;
import '../trash/trash_purge.dart';
import 'database_providers.dart';
import 'event_notes_providers.dart';
import 'sync_providers.dart';

const _lastKey = 'pref.trashPurge.last', _holdKey = 'pref.trashPurge.hold', _seenKey = 'pref.trashPurge.seen';

/// Xóa hẳn ghi chú KHÔNG GIAN CÁ NHÂN đã quá hạn trong thùng rác; trả số ghi chú đã xóa. Không gian chung do máy chủ lo (Q265).
/// Chỉ DB gốc (cá nhân), dù đang mở không gian nào. Lỗi của một ghi chú không chặn ghi chú khác; không bao giờ ném ra ngoài.
final trashAutoPurgeProvider = Provider<Future<int> Function()>((ref) => () async {
      final prefs = ref.read(sharedPreferencesProvider);
      if (prefs == null || !ref.read(useLocalDataProvider)) return 0;
      try {
        final now = ref.read(clockProvider)().toUtc();
        DateTime? at(String key) => DateTime.tryParse(prefs.getString(key) ?? '');
        final last = at(_lastKey);
        final gate = purgeGate(now: now, last: last, holdFrom: at(_holdKey));
        final db = ref.read(baseDatabaseProvider);
        final trashed = await db.notes.listTrashed();
        // Cập nhật cả ở lần bị chốt, để ghi chú còn hạn được ghi nhận trước khi giờ máy kịp nhảy.
        final ledgerKey = '$_seenKey.${db.workspaceId}';
        final hold = purgeHold(prefs.getString(ledgerKey), now: now, last: last, trashed: [
          for (final n in trashed)
            if (n.deletedAt case final d?) (id: n.doc.id, trashedAt: d, expiresAt: d.add(const Duration(days: TrashedNote.retentionDays))),
        ]);
        await prefs.setString(ledgerKey, hold.ledger);
        await prefs.setString(_lastKey, now.toIso8601String());
        gate.holdFrom == null ? await prefs.remove(_holdKey) : await prefs.setString(_holdKey, gate.holdFrom!.toIso8601String());
        if (!gate.run) return 0;

        // Chỉ chờ gửi khi đồng bộ đang chạy. Đồng bộ tắt (mặc định) thì thao tác bỏ vào thùng rác nằm mãi trong hàng đợi; nếu bật lại sau này,
        // thao tác xóa mang revision cũ nên máy chủ báo xung đột khi ghi chú đã đổi ở máy khác, không xóa nhầm.
        final keepPending = ref.read(syncBlockProvider) == SyncBlock.none;
        final repo = DriftTrashRepository(db, now: () => now, actorId: () => ref.read(currentUserIdProvider), outbox: ref.read(baseOutboxRecorderProvider), removeFiles: ref.read(localFileRemoverProvider));
        var purged = 0;
        for (final n in trashed) {
          if (hold.held.contains(n.doc.id)) continue;
          try {
            if (await repo.purgeExpired(n.doc.id, now, keepPending: keepPending)) purged++;
          } catch (_) {} // để lần sau; ghi chú khác vẫn được dọn
        }
        if (purged > 0) ref.invalidate(eventNotesProvider);
        return purged;
      } catch (_) {
        return 0;
      }
    }, dependencies: [eventNotesProvider]);
