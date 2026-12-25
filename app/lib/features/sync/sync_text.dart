import '../../l10n/note_text_l10n.dart';
import 'dart:convert';

import '../../core/models/workspace_role.dart';
import '../../core/utils/note_time.dart';
import '../../core/widgets/app_widgets.dart';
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
  final raw = body['title'] ?? body['name'] ?? (op.entity == 'comment' && set is Map ? set['body'] : null);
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

/// Mô tả thao tác kèm số lần đã thử gửi (nếu có).
String pendingItemSubtitle(AppLocalizations l, String subtitle, int attempts) => attempts > 0 ? l.syncAttemptsSuffix(subtitle, attempts) : subtitle;
