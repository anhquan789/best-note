import 'dart:convert';

import '../../core/models/workspace_role.dart';
import '../../core/utils/note_time.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/db/outbox_op.dart';
import '../../data/sync/sync_coordinator.dart';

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
const _entities = <String, (String, NoteTone, String, String)>{
  'note': ('note', NoteTone.info, 'ghi chú', 'Ghi chú'),
  'event': ('calendar', NoteTone.warn, 'sự kiện', 'Sự kiện'),
  'task': ('checklist', NoteTone.ok, 'việc', 'Việc'),
  'folder': ('folder', NoteTone.neutral, 'thư mục', 'Thư mục'),
  'folders': ('folder', NoteTone.neutral, 'thứ tự thư mục', 'Thứ tự thư mục'),
  'tag': ('tag', NoteTone.neutral, 'thẻ', 'Thẻ'),
  'template': ('star', NoteTone.neutral, 'mẫu', 'Mẫu'),
  'member': ('users', NoteTone.info, 'thành viên', 'Thành viên'),
};

SyncItem describeOp(OutboxOp op) {
  final body = _body(op.payload);
  final known = _entities[op.entity];
  if (known == null) {
    return SyncItem(icon: 'info', tone: NoteTone.neutral, title: 'Thay đổi', subtitle: switch (op.kind) { OutboxKind.create => 'Tạo mới', OutboxKind.update => 'Cập nhật', OutboxKind.delete => 'Xóa' });
  }
  final (icon, tone, noun, general) = known;
  final raw = body['title'] ?? body['name'];
  final named = raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
  final title = named == null ? general : (op.entity == 'tag' ? '#$named' : named);

  final String subtitle;
  var outIcon = icon;
  var outTone = tone;
  if (op.entity == 'note' && op.kind == OutboxKind.update && body.containsKey('deletedAt')) {
    subtitle = body['deletedAt'] == null ? 'Khôi phục từ thùng rác' : 'Chuyển vào thùng rác';
  } else if (op.entity == 'note' && op.kind == OutboxKind.delete) {
    subtitle = 'Xóa vĩnh viễn';
    outIcon = 'trash';
    outTone = NoteTone.neutral;
  } else if (op.entity == 'folders') {
    subtitle = 'Sắp xếp lại';
  } else if (op.entity == 'tag' && op.kind == OutboxKind.delete && body.containsKey('mergeInto')) {
    subtitle = 'Gộp vào thẻ khác';
  } else if (op.entity == 'member') {
    final role = WorkspaceRole.values.where((r) => r.name == body['role']).firstOrNull;
    subtitle = role == null ? 'Đổi vai trò' : 'Đổi vai trò thành ${role.label}';
  } else {
    subtitle = switch (op.kind) { OutboxKind.create => 'Tạo $noun', OutboxKind.update => 'Sửa $noun', OutboxKind.delete => 'Xóa $noun' };
  }
  return SyncItem(icon: outIcon, tone: outTone, title: title, subtitle: subtitle);
}

class SyncHeadline {
  const SyncHeadline(this.title, this.text);
  final String title, text;
}

/// Tiêu đề và lời giải thích của trung tâm đồng bộ theo trạng thái.
SyncHeadline syncHeadline(SyncStatus s) {
  switch (s.mode) {
    case SyncMode.pending:
      if (s.pending == 0 && (s.conflicts > 0 || s.rejected > 0)) {
        final c = '${s.conflicts} xung đột', r = '${s.rejected} thay đổi bị từ chối';
        final text = s.conflicts > 0 && s.rejected > 0 ? '$c và $r đang chờ bạn xử lý.' : (s.conflicts > 0 ? '$c đang chờ bạn xử lý.' : '$r đang chờ bạn xem.');
        return SyncHeadline('Có thay đổi cần xem', text);
      }
      return SyncHeadline('${s.pending} thay đổi chờ gửi', 'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.');
    case SyncMode.syncing:
      return const SyncHeadline('Đang đồng bộ…', 'Đang gửi và nhận thay đổi. Bạn cứ dùng app bình thường.');
    case SyncMode.synced:
      return const SyncHeadline('Đã đồng bộ', 'Mọi thay đổi đã lên máy chủ. Có thể tắt app yên tâm.');
    case SyncMode.offline:
      return SyncHeadline('Bạn đang ngoại tuyến', 'Thay đổi sẽ được đồng bộ khi có mạng. ${s.pending > 0 ? 'Đang chờ ${s.pending} thay đổi.' : 'Hiện không có thay đổi nào đang chờ.'}');
    case SyncMode.error:
      return const SyncHeadline('Chưa đồng bộ được', 'Chưa kết nối được máy chủ. Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.');
  }
}

/// "Đồng bộ lần cuối: ..." theo giờ của người xem.
String formatLastSynced(DateTime? at, DateTime now, String tz) {
  if (at == null) return 'Chưa đồng bộ lần nào';
  if (now.difference(at) < const Duration(minutes: 1)) return 'Đồng bộ lần cuối: vừa xong';
  final label = formatNoteTime(at, now, tz);
  final text = RegExp(r'^\d\d:\d\d$').hasMatch(label) ? '$label hôm nay' : (label == 'Hôm qua' ? 'hôm qua' : label);
  return 'Đồng bộ lần cuối: $text';
}

/// Tiêu đề và lời giải thích của màn "Thay đổi chưa đồng bộ" (chi tiết hàng đợi).
SyncHeadline pendingHeadline(SyncStatus s) {
  if (s.pending == 0) {
    return s.conflicts + s.rejected > 0
        ? const SyncHeadline('Không có thay đổi chờ gửi', 'Một số thay đổi cần bạn xem ở trung tâm đồng bộ.')
        : const SyncHeadline('Đã đồng bộ tất cả', 'Không có thay đổi nào đang chờ.');
  }
  return switch (s.mode) {
    SyncMode.syncing => const SyncHeadline('Đang gửi…', 'Đang gửi thay đổi lên máy chủ. Bạn cứ dùng app bình thường.'),
    SyncMode.offline => SyncHeadline('${s.pending} thay đổi đang chờ mạng', 'Bạn đang ngoại tuyến. Thay đổi sẽ được đồng bộ khi có mạng.'),
    SyncMode.error => const SyncHeadline('Chưa gửi được', 'Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.'),
    _ => SyncHeadline('${s.pending} thay đổi chờ gửi', 'Sẽ tự gửi khi có mạng ổn định.'),
  };
}

/// Mô tả thao tác kèm số lần đã thử gửi (nếu có).
String pendingItemSubtitle(String subtitle, int attempts) => attempts > 0 ? '$subtitle · đã thử $attempts lần' : subtitle;
