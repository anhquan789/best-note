import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/note_text_l10n.dart';
import '../../data/firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import '../../data/providers/sync_providers.dart' show SyncBlock, syncBlockProvider;
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import '../models/workspace_role.dart';
import '../utils/note_time.dart';
import 'app_widgets.dart';
import '../../data/db/outbox_op.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/role_l10n.dart';

/// Một thao tác chờ gửi, mô tả cho người dùng (không lộ id hay JSON).
class SyncItem {
  const SyncItem({required this.icon, required this.tone, required this.title, required this.subtitle});
  final String icon, title, subtitle;
  final NoteTone tone;
}

Map<String, Object?> _body(String payload) {
  try {
    final v = jsonDecode(payload);
    return v is Map<String, Object?> ? v : const {};
  } catch (_) {
    return const {};
  }
}

// (biểu tượng, sắc thái, danh từ thường, tên chung)
Map<String, (String, NoteTone, String, String)> _entities(AppLocalizations l) => {
      'note': ('note', NoteTone.info, l.syncEntNoteLower, l.syncEntNote),
      'event': ('calendar', NoteTone.warn, l.syncEntEventLower, l.syncEntEvent),
      'task': ('checklist', NoteTone.ok, l.syncEntTaskLower, l.syncEntTask),
      'folder': ('folder', NoteTone.neutral, l.syncEntFolderLower, l.syncEntFolder),
      'folders': ('folder', NoteTone.neutral, l.syncEntFoldersLower, l.syncEntFolders),
      'tag': ('tag', NoteTone.neutral, l.syncEntTagLower, l.syncEntTag),
      'template': ('star', NoteTone.neutral, l.syncEntTemplateLower, l.syncEntTemplate),
      'member': ('users', NoteTone.info, l.syncEntMemberLower, l.syncEntMember),
      'comment': ('note', NoteTone.info, l.syncEntCommentLower, l.syncEntComment),
    };

SyncItem describeOp(AppLocalizations l, OutboxOp op) {
  final body = _body(op.payload);
  final known = _entities(l)[op.entity];
  if (known == null) {
    return SyncItem(icon: 'info', tone: NoteTone.neutral, title: l.syncOpChange, subtitle: switch (op.kind) { OutboxKind.create => l.syncOpCreateNew, OutboxKind.update => l.syncOpUpdate, OutboxKind.delete => l.syncOpDelete });
  }
  final (icon, tone, noun, general) = known;
  // Bình luận: hiện chính lời đã viết, để thao tác bị từ chối vẫn đọc và chép lại được.
  final set = body['set'];
  final raw = body['title'] ?? body['name'] ?? (op.entity == 'comment' && set is Map ? set['body'] : null) ?? op.label;
  final named = raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
  final title = named == null ? general : (op.entity == 'tag' ? '#$named' : named);

  final String subtitle;
  var outIcon = icon;
  var outTone = tone;
  if (op.entity == 'note' && op.kind == OutboxKind.update && body.containsKey('deletedAt')) {
    subtitle = body['deletedAt'] == null ? l.syncOpRestore : l.syncOpToTrash;
  } else if (op.entity == 'note' && op.kind == OutboxKind.delete) {
    subtitle = l.syncOpDeleteForever;
    outIcon = 'trash';
    outTone = NoteTone.neutral;
  } else if (op.entity == 'folders') {
    subtitle = l.syncOpReorder;
  } else if (op.entity == 'tag' && op.kind == OutboxKind.delete && body.containsKey('mergeInto')) {
    subtitle = l.syncOpMergeTag;
  } else if (op.entity == 'member') {
    final role = WorkspaceRole.values.where((r) => r.name == body['role']).firstOrNull;
    subtitle = role == null ? l.syncOpRoleChange : l.syncOpRoleChangeTo(l.roleName(role));
  } else {
    subtitle = switch (op.kind) { OutboxKind.create => l.syncOpCreateNoun(noun), OutboxKind.update => l.syncOpEditNoun(noun), OutboxKind.delete => l.syncOpDeleteNoun(noun) };
  }
  return SyncItem(icon: outIcon, tone: outTone, title: title, subtitle: subtitle);
}

class SyncHeadline {
  const SyncHeadline(this.title, this.text);
  final String title, text;
}

/// Tiêu đề và lời giải thích của trung tâm đồng bộ theo trạng thái.
SyncHeadline syncHeadline(AppLocalizations l, SyncStatus s) {
  if (s.firstDownload) return SyncHeadline(l.syncHeadFirstDownload, l.syncHeadFirstDownloadText);
  switch (s.mode) {
    case SyncMode.pending:
      if (s.pending == 0 && (s.conflicts > 0 || s.rejected > 0)) {
        final c = l.syncHeadConflicts(s.conflicts), r = l.syncHeadRejected(s.rejected);
        final text = s.conflicts > 0 && s.rejected > 0 ? l.syncHeadBoth(c, r) : (s.conflicts > 0 ? l.syncHeadConflictsOnly(c) : l.syncHeadRejectedOnly(r));
        return SyncHeadline(l.syncHeadNeedsReview, text);
      }
      return SyncHeadline(l.syncHeadPending(s.pending), l.syncHeadPendingText);
    case SyncMode.syncing:
      return SyncHeadline(l.syncSyncingBtn, l.syncHeadSyncingText);
    case SyncMode.synced:
      return SyncHeadline(l.syncHeadSynced, l.syncHeadSyncedText);
    case SyncMode.offline:
      return SyncHeadline(l.syncHeadOffline, s.pending > 0 ? l.syncHeadOfflineWaiting(s.pending) : l.syncHeadOfflineNone);
    case SyncMode.error:
      return SyncHeadline(l.syncHeadError, s.errorCode == 'permission' ? l.syncHeadErrorPermissionText : l.syncHeadErrorText);
    case SyncMode.disabled:
      return SyncHeadline(l.syncHeadDisabled, l.syncHeadDisabledText);
  }
}

/// "Đồng bộ lần cuối: ..." theo giờ của người xem.
String formatLastSynced(AppLocalizations l, DateTime? at, DateTime now, String tz) {
  if (at == null) return l.syncLastNever;
  if (now.difference(at) < const Duration(minutes: 1)) return l.syncLastJustNow;
  final label = noteTimeOf(at, now, tz);
  final text = switch (label.kind) {
    NoteTimeKind.clock => l.syncLastToday(label.text),
    NoteTimeKind.yesterday => l.syncLastYesterday,
    _ => l.noteTimeText(label),
  };
  return l.syncLastSynced(text);
}

/// Tiêu đề và lời giải thích của màn "Thay đổi chưa đồng bộ" (chi tiết hàng đợi).
SyncHeadline pendingHeadline(AppLocalizations l, SyncStatus s) {
  if (s.firstDownload) return SyncHeadline(l.syncHeadFirstDownload, l.syncHeadFirstDownloadText);
  if (s.mode == SyncMode.disabled && s.pending == 0) return SyncHeadline(l.syncHeadDisabled, l.syncHeadDisabledText);
  if (s.pending == 0) {
    return s.conflicts + s.rejected > 0
        ? SyncHeadline(l.syncPHeadNone, l.syncPHeadNoneReview)
        : SyncHeadline(l.syncPHeadAllSynced, l.syncPHeadAllSyncedText);
  }
  return switch (s.mode) {
    SyncMode.syncing => SyncHeadline(l.syncSending, l.syncPHeadSyncingText),
    SyncMode.offline => SyncHeadline(l.syncPHeadOffline(s.pending), l.syncPHeadOfflineText),
    SyncMode.error => SyncHeadline(l.syncPHeadError, s.errorCode == 'permission' ? l.syncHeadErrorPermissionText : l.syncPHeadErrorText),
    SyncMode.disabled => SyncHeadline(l.syncHeadDisabled, l.syncHeadDisabledText),
    _ => SyncHeadline(l.syncHeadPending(s.pending), l.syncPHeadPendingText),
  };
}

/// Câu hứa "sẽ đồng bộ / gửi / gộp khi có mạng" ([whenSyncing]) chỉ đúng khi đồng bộ chạy được; chưa chạy được thì chỉ nói đã lưu trên máy này.
/// [saved]: câu đứng sau một thao tác vừa lưu (không nhắc mất mạng); [otherwise]: câu thay thế riêng khi hai câu chung không hợp chỗ.
String offlineCopy(AppLocalizations l, SyncBlock block, String whenSyncing, {bool saved = false, String? otherwise}) =>
    block == SyncBlock.none ? whenSyncing : otherwise ?? (saved ? l.savedLocalOnly : l.offlineLocalOnly);

/// Câu nhắc "cả team" ([team]) chỉ đúng ở không gian chung đang đồng bộ; còn lại dùng [solo].
String teamCopy(WidgetRef ref, String team, {required String solo}) {
  final ws = ref.watch(currentWorkspaceIdProvider);
  final block = ref.watch(syncBlockProvider);
  final shared = !isPersonalWorkspaceId(ws);
  return shared && block == SyncBlock.none ? team : solo;
}

/// Giọng của viên trạng thái ngắn (màn Ghi chú, Lịch ngoại tuyến).
enum SyncPillTone { ok, warn, danger, busy }

typedef SyncPill = ({String text, SyncPillTone tone});

/// Chỉ ghi "Đã đồng bộ" khi đồng bộ chạy được, không còn thao tác chờ, xung đột, bị từ chối và lần gần nhất thành công (#626).
/// null khi chưa biết trạng thái: không khẳng định gì.
SyncPill? syncPill(AppLocalizations l, {required SyncBlock block, required SyncStatus? status, required bool offline}) {
  if (block != SyncBlock.none) return (text: l.settingsSyncLocalOnly, tone: SyncPillTone.warn);
  final s = status;
  if (s == null) return null;
  if (s.conflicts + s.rejected > 0) return (text: l.syncHeadNeedsReview, tone: SyncPillTone.warn);
  if (offline || s.mode == SyncMode.offline) return (text: s.pending > 0 ? l.settingsSyncOfflinePending(s.pending) : l.notesOffline, tone: SyncPillTone.warn);
  if (s.mode == SyncMode.syncing) return (text: l.settingsStatusSyncing, tone: SyncPillTone.busy);
  if (s.mode == SyncMode.error) return (text: l.settingsStatusError, tone: SyncPillTone.danger);
  if (s.pending > 0) return (text: l.syncHeadPending(s.pending), tone: SyncPillTone.warn);
  if (s.mode == SyncMode.disabled) return (text: l.settingsSyncLocalOnly, tone: SyncPillTone.warn);
  if (s.lastSyncedAt == null) return (text: l.syncLastNever, tone: SyncPillTone.warn);
  return (text: l.notesSynced, tone: SyncPillTone.ok);
}

/// Mô tả thao tác kèm số lần đã thử gửi (nếu có).
String pendingItemSubtitle(AppLocalizations l, String subtitle, int attempts) => attempts > 0 ? l.syncAttemptsSuffix(subtitle, attempts) : subtitle;
