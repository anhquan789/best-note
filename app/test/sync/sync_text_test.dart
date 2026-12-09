import 'package:best_note/core/widgets/app_icon.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_text.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final l = lookupAppLocalizations(const Locale('vi'));

OutboxOp op(String entity, OutboxKind kind, String payload, {String id = 'x'}) => OutboxOp(opId: 'o', entity: entity, entityId: id, kind: kind, payload: payload, baseRevision: 0, createdAt: DateTime.utc(2026, 11, 20));

void main() {
  pendingTextTests();
  group('describeOp: mô tả thao tác chờ cho người dùng', () {
    // (thực thể, loại, payload, biểu tượng, sắc thái, tiêu đề, mô tả)
    final cases = <(String, OutboxKind, String, String, NoteTone, String, String)>[
      ('note', OutboxKind.create, '{"title":"Họp kế hoạch"}', 'note', NoteTone.info, 'Họp kế hoạch', 'Tạo ghi chú'),
      ('note', OutboxKind.update, '{"title":"顧客インタビュー"}', 'note', NoteTone.info, '顧客インタビュー', 'Sửa ghi chú'),
      ('note', OutboxKind.update, '{"deletedAt":null}', 'note', NoteTone.info, 'Ghi chú', 'Khôi phục từ thùng rác'),
      ('note', OutboxKind.update, '{"deletedAt":"2026-11-20T08:00:00.000Z","deletedBy":"u1"}', 'note', NoteTone.info, 'Ghi chú', 'Chuyển vào thùng rác'),
      ('note', OutboxKind.delete, '{}', 'trash', NoteTone.neutral, 'Ghi chú', 'Xóa vĩnh viễn'),
      ('event', OutboxKind.update, '{"title":"Retro sprint 13"}', 'calendar', NoteTone.warn, 'Retro sprint 13', 'Sửa sự kiện'),
      ('event', OutboxKind.delete, '{}', 'calendar', NoteTone.warn, 'Sự kiện', 'Xóa sự kiện'),
      ('task', OutboxKind.create, '{"title":"Gửi báo giá"}', 'checklist', NoteTone.ok, 'Gửi báo giá', 'Tạo việc'),
      ('folder', OutboxKind.update, '{"name":"Họp hằng tuần"}', 'folder', NoteTone.neutral, 'Họp hằng tuần', 'Sửa thư mục'),
      ('folder', OutboxKind.delete, '{"notesToTrash":true}', 'folder', NoteTone.neutral, 'Thư mục', 'Xóa thư mục'),
      ('folders', OutboxKind.update, '{"ids":["a","b"]}', 'folder', NoteTone.neutral, 'Thứ tự thư mục', 'Sắp xếp lại'),
      ('tag', OutboxKind.create, '{"name":"kế-hoạch"}', 'tag', NoteTone.neutral, '#kế-hoạch', 'Tạo thẻ'),
      ('tag', OutboxKind.delete, '{"mergeInto":"t2"}', 'tag', NoteTone.neutral, 'Thẻ', 'Gộp vào thẻ khác'),
      ('template', OutboxKind.create, '{"name":"Họp 1-1"}', 'star', NoteTone.neutral, 'Họp 1-1', 'Tạo mẫu'),
      ('member', OutboxKind.update, '{"role":"admin","expected":"editor"}', 'users', NoteTone.info, 'Thành viên', 'Đổi vai trò thành Quản trị viên'),
    ];
    for (final (entity, kind, payload, icon, tone, title, subtitle) in cases) {
      test('$entity/${kind.name} $payload → "$title" · $subtitle', () {
        final d = describeOp(l, op(entity, kind, payload));
        expect((d.icon, d.tone, d.title, d.subtitle), (icon, tone, title, subtitle));
      });
    }

    test('payload hỏng hoặc thiếu trường: không sập, dùng tên chung', () {
      expect(describeOp(l, op('note', OutboxKind.update, 'không phải json')).title, 'Ghi chú');
      expect(describeOp(l, op('note', OutboxKind.update, '[1,2]')).title, 'Ghi chú');
      expect(describeOp(l, op('note', OutboxKind.update, '{"title":""}')).title, 'Ghi chú');
      expect(describeOp(l, op('member', OutboxKind.update, '{"role":"khong-co"}')).subtitle, 'Đổi vai trò');
    });

    test('thực thể lạ (phiên bản app mới hơn): vẫn mô tả được', () {
      final d = describeOp(l, op('something', OutboxKind.create, '{}'));
      expect((d.icon, d.title, d.subtitle), ('info', 'Thay đổi', 'Tạo mới'));
    });

    test('biểu tượng luôn là tên có trong bộ biểu tượng (tránh lỗi null khi dựng)', () {
      for (final e in ['note', 'event', 'task', 'folder', 'folders', 'tag', 'template', 'member', 'lạ']) {
        for (final k in OutboxKind.values) {
          expect(AppIcon.names, contains(describeOp(l, op(e, k, '{}')).icon));
        }
      }
    });
  });

  group('syncHeadline: tiêu đề và lời giải thích theo trạng thái', () {
    SyncStatus s(SyncMode m, {int p = 0, int c = 0, int r = 0}) => SyncStatus(mode: m, pending: p, conflicts: c, rejected: r);
    final cases = <(SyncStatus, String, String)>[
      (s(SyncMode.pending, p: 5), '5 thay đổi chờ gửi', 'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.'),
      (s(SyncMode.pending, p: 1), '1 thay đổi chờ gửi', 'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.'),
      (s(SyncMode.pending, c: 1, r: 2), 'Có thay đổi cần xem', '1 xung đột và 2 thay đổi bị từ chối đang chờ bạn xử lý.'),
      (s(SyncMode.pending, c: 2), 'Có thay đổi cần xem', '2 xung đột đang chờ bạn xử lý.'),
      (s(SyncMode.pending, r: 1), 'Có thay đổi cần xem', '1 thay đổi bị từ chối đang chờ bạn xem.'),
      (s(SyncMode.pending, p: 3, c: 1), '3 thay đổi chờ gửi', 'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.'),
      (s(SyncMode.syncing, p: 2), 'Đang đồng bộ…', 'Đang gửi và nhận thay đổi. Bạn cứ dùng app bình thường.'),
      (s(SyncMode.synced), 'Đã đồng bộ', 'Mọi thay đổi đã lên máy chủ. Có thể tắt app yên tâm.'),
      (s(SyncMode.offline, p: 5), 'Bạn đang ngoại tuyến', 'Thay đổi sẽ được đồng bộ khi có mạng. Đang chờ 5 thay đổi.'),
      (s(SyncMode.offline), 'Bạn đang ngoại tuyến', 'Thay đổi sẽ được đồng bộ khi có mạng. Hiện không có thay đổi nào đang chờ.'),
      (s(SyncMode.error, p: 2), 'Chưa đồng bộ được', 'Chưa kết nối được máy chủ. Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.'),
    ];
    for (final (st, title, text) in cases) {
      test('${st.mode.name} p${st.pending} c${st.conflicts} r${st.rejected}', () {
        final h = syncHeadline(l, st);
        expect((h.title, h.text), (title, text));
      });
    }
  });

  group('formatLastSynced', () {
    const tz = 'Asia/Ho_Chi_Minh';
    final now = DateTime.utc(2026, 11, 20, 8); // 15:00 giờ Việt Nam
    final cases = <(DateTime?, String)>[
      (null, 'Chưa đồng bộ lần nào'),
      (DateTime.utc(2026, 11, 20, 7, 59, 30), 'Đồng bộ lần cuối: vừa xong'),
      (DateTime.utc(2026, 11, 20, 7, 5), 'Đồng bộ lần cuối: 14:05 hôm nay'),
      (DateTime.utc(2026, 11, 19, 7, 5), 'Đồng bộ lần cuối: hôm qua'),
      (DateTime.utc(2026, 11, 14, 7, 5), 'Đồng bộ lần cuối: T7'),
      (DateTime.utc(2026, 10, 1, 7, 5), 'Đồng bộ lần cuối: 01/10'),
      (DateTime.utc(2026, 11, 20, 9), 'Đồng bộ lần cuối: vừa xong'),
    ];
    for (final (at, want) in cases) {
      test('$at → $want', () => expect(formatLastSynced(l, at, now, tz), want));
    }
  });
}

// (màn "Thay đổi chưa đồng bộ")
void pendingTextTests() {
  SyncStatus s(SyncMode m, {int p = 0, int c = 0, int r = 0}) => SyncStatus(mode: m, pending: p, conflicts: c, rejected: r);
  group('pendingHeadline', () {
    final cases = <(SyncStatus, String, String)>[
      (s(SyncMode.pending, p: 5), '5 thay đổi chờ gửi', 'Sẽ tự gửi khi có mạng ổn định.'),
      (s(SyncMode.syncing, p: 3), 'Đang gửi…', 'Đang gửi thay đổi lên máy chủ. Bạn cứ dùng app bình thường.'),
      (s(SyncMode.offline, p: 5), '5 thay đổi đang chờ mạng', 'Bạn đang ngoại tuyến. Thay đổi sẽ được đồng bộ khi có mạng.'),
      (s(SyncMode.error, p: 2), 'Chưa gửi được', 'Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.'),
      (s(SyncMode.synced), 'Đã đồng bộ tất cả', 'Không có thay đổi nào đang chờ.'),
      (s(SyncMode.pending, c: 1, r: 1), 'Không có thay đổi chờ gửi', 'Một số thay đổi cần bạn xem ở trung tâm đồng bộ.'),
      (s(SyncMode.offline), 'Đã đồng bộ tất cả', 'Không có thay đổi nào đang chờ.'),
    ];
    for (final (st, title, text) in cases) {
      test('${st.mode.name} p${st.pending} c${st.conflicts} r${st.rejected}', () {
        final h = pendingHeadline(l, st);
        expect((h.title, h.text), (title, text));
      });
    }
  });

  group('pendingItemSubtitle', () {
    test('chưa thử lần nào: giữ nguyên mô tả; đã thử thì thêm số lần', () {
      expect(pendingItemSubtitle(l, 'Sửa ghi chú', 0), 'Sửa ghi chú');
      expect(pendingItemSubtitle(l, 'Sửa ghi chú', 1), 'Sửa ghi chú · đã thử 1 lần');
      expect(pendingItemSubtitle(l, 'Sửa ghi chú', 12), 'Sửa ghi chú · đã thử 12 lần');
    });
  });
}
