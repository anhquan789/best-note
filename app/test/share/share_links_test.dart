import 'dart:math';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/utils/secure_code.dart';
import 'package:best_note/data/share/share_links.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 12, 10, 3);
const host = 'dev.teamnotes.example';

/// SCR-SHARE-INVITE / SCR-SHARE-EVENT / SCR-LINK-OPEN / SCR-LINK-PREVIEW: token, băm, hạn, lượt dùng, thu hồi, phân tích liên kết, thẻ xem trước.
void main() {
  group('token', () {
    test('đủ mạnh: ≥ 128 bit entropy, 22+ ký tự base62', () {
      expect(secureCodeLength * (log(62) / log(2)), greaterThanOrEqualTo(128));
      final v = LinkVault();
      final token = v.issue(kind: LinkKind.event, targetId: 'e1', nowUtc: t0).token;
      expect(token.length, greaterThanOrEqualTo(22));
      expect(RegExp(r'^[0-9A-Za-z]+$').hasMatch(token), isTrue);
    });
    test('2000 token liên tiếp không trùng nhau và không có tiền tố chung', () {
      final v = LinkVault();
      final tokens = {for (var i = 0; i < 2000; i++) v.issue(kind: LinkKind.note, targetId: 'n$i', nowUtc: t0).token};
      expect(tokens, hasLength(2000));
      expect(tokens.map((t) => t.substring(0, 3)).toSet().length, greaterThan(500), reason: 'phân bố ký tự đầu đủ rộng, không đoán được theo thứ tự');
    });
    test('token sinh từ nguồn ngẫu nhiên truyền vào là tất định (để test), mặc định thì khác nhau', () {
      final a = LinkVault().issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, random: Random(1)).token;
      final b = LinkVault().issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, random: Random(1)).token;
      expect(a, b);
      expect(LinkVault().issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0).token, isNot(LinkVault().issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0).token));
    });
  });

  group('chỉ lưu băm', () {
    test('bản ghi mang băm SHA-256 của token, không mang token; không chuỗi nào đang lưu chứa token', () {
      final v = LinkVault();
      final issued = v.issue(kind: LinkKind.invite, targetId: 'w1', role: WorkspaceRole.editor, nowUtc: t0);
      expect(issued.record.tokenHash, hashLinkToken(issued.token));
      expect(issued.record.tokenHash, hasLength(64));
      expect(issued.record.tokenHash, isNot(issued.token));
      expect(v.storedStrings.any((s) => s.contains(issued.token)), isFalse);
    });
    test('hashLinkToken ổn định và khác nhau theo token', () {
      expect(hashLinkToken('abc'), hashLinkToken('abc'));
      expect(hashLinkToken('abc'), isNot(hashLinkToken('abd')));
      expect(hashLinkToken('abc'), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    });
    test('tra cứu bằng token đúng; token sai, rỗng, quá ngắn hay rác thì không thấy và không ném lỗi', () {
      final v = LinkVault();
      final issued = v.issue(kind: LinkKind.event, targetId: 'e1', nowUtc: t0);
      expect(v.lookup(issued.token)?.id, issued.record.id);
      for (final bad in ['', 'x', 'a' * 22, issued.token.toLowerCase() == issued.token ? issued.token.toUpperCase() : issued.token.toLowerCase(), '💥', '../etc']) {
        expect(v.lookup(bad), isNull, reason: bad);
      }
    });
  });

  group('trạng thái: hết hạn, thu hồi, hết lượt', () {
    LinkRecord rec({DateTime? exp, int? max, int uses = 0, DateTime? revoked}) => LinkRecord(id: 'l', kind: LinkKind.event, targetId: 'e', tokenHash: 'h', createdAtUtc: t0, expiresAtUtc: exp, maxUses: max, uses: uses, revokedAtUtc: revoked);

    test('còn dùng được khi không hạn, không giới hạn lượt', () => expect(statusOf(rec(), t0.add(const Duration(days: 999))), LinkStatus.valid));
    test('hạn dùng: trước hạn 1 giây còn, đúng hạn là hết, sau hạn hết', () {
      final exp = t0.add(const Duration(hours: 24));
      expect(statusOf(rec(exp: exp), exp.subtract(const Duration(seconds: 1))), LinkStatus.valid);
      expect(statusOf(rec(exp: exp), exp), LinkStatus.expired);
      expect(statusOf(rec(exp: exp), exp.add(const Duration(seconds: 1))), LinkStatus.expired);
    });
    test('lượt dùng: −1 còn, đúng bằng thì hết, vượt thì hết', () {
      expect(statusOf(rec(max: 3, uses: 2), t0), LinkStatus.valid);
      expect(statusOf(rec(max: 3, uses: 3), t0), LinkStatus.exhausted);
      expect(statusOf(rec(max: 3, uses: 4), t0), LinkStatus.exhausted);
      expect(statusOf(rec(max: 0), t0), LinkStatus.exhausted, reason: 'giới hạn 0 lượt thì không dùng được');
    });
    test('thu hồi thắng hết hạn, hết hạn thắng hết lượt', () {
      final past = t0.subtract(const Duration(hours: 1));
      expect(statusOf(rec(exp: past, revoked: t0), t0), LinkStatus.revoked);
      expect(statusOf(rec(exp: past, max: 1, uses: 1), t0), LinkStatus.expired);
      expect(statusOf(rec(max: 1, uses: 1, revoked: t0), t0), LinkStatus.revoked);
    });
  });

  group('dùng liên kết (redeem)', () {
    test('mỗi lần hợp lệ tăng số lượt; tới giới hạn thì lần sau báo hết lượt và không tăng nữa', () {
      final v = LinkVault();
      final i = v.issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.viewer, nowUtc: t0, maxUses: 2);
      expect(v.redeem(i.token, t0).status, LinkStatus.valid);
      expect(v.redeem(i.token, t0).status, LinkStatus.valid);
      final third = v.redeem(i.token, t0);
      expect(third.status, LinkStatus.exhausted);
      expect(third.record!.uses, 2);
    });
    test('hết hạn: báo hết hạn, không tăng lượt', () {
      final v = LinkVault();
      final i = v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, ttl: LinkTtl.day.duration);
      expect(v.redeem(i.token, t0.add(const Duration(hours: 23))).status, LinkStatus.valid);
      final late = v.redeem(i.token, t0.add(const Duration(hours: 24)));
      expect(late.status, LinkStatus.expired);
      expect(late.record!.uses, 1);
    });
    test('thu hồi có hiệu lực ngay; thu hồi hai lần: lần hai false; không có mã: false', () {
      final v = LinkVault();
      final i = v.issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.editor, nowUtc: t0);
      expect(v.revoke(i.record.id, t0), isTrue);
      expect(v.redeem(i.token, t0).status, LinkStatus.revoked);
      expect(v.revoke(i.record.id, t0), isFalse);
      expect(v.revoke('khong-co', t0), isFalse);
    });
    test('token không tồn tại: notFound và không có bản ghi', () {
      final r = LinkVault().redeem('khongcotokennaoca1234567', t0);
      expect((r.status, r.record), (LinkStatus.notFound, null));
    });
    test('liên kết cũ vẫn dùng được khi tạo liên kết mới cho cùng mục tiêu (không ghi đè)', () {
      final v = LinkVault();
      final a = v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0);
      final b = v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0);
      expect(v.redeem(a.token, t0).status, LinkStatus.valid);
      expect(v.redeem(b.token, t0).status, LinkStatus.valid);
    });
  });

  group('phát hành: vai trò và dữ liệu', () {
    test('lời mời chỉ cấp xem, bình luận hoặc chỉnh sửa; quản trị viên và chủ sở hữu bị từ chối', () {
      final v = LinkVault();
      for (final r in inviteLinkRoles) {
        expect(v.issue(kind: LinkKind.invite, targetId: 'w', role: r, nowUtc: t0).record.role, r);
      }
      for (final r in [WorkspaceRole.admin, WorkspaceRole.owner]) {
        expect(() => v.issue(kind: LinkKind.invite, targetId: 'w', role: r, nowUtc: t0), throwsArgumentError, reason: r.name);
      }
      expect(() => v.issue(kind: LinkKind.invite, targetId: 'w', nowUtc: t0), throwsArgumentError, reason: 'lời mời bắt buộc có vai trò');
    });
    test('liên kết sự kiện/ghi chú không mang vai trò; giữ lần xảy ra của sự kiện lặp', () {
      final v = LinkVault();
      final occ = DateTime.utc(2026, 10, 26, 2);
      final r = v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, occurrenceUtc: occ).record;
      expect((r.role, r.occurrenceUtc), (null, occ));
      expect(() => v.issue(kind: LinkKind.event, targetId: 'e', role: WorkspaceRole.editor, nowUtc: t0), throwsArgumentError);
    });
    test('hạn dùng và giới hạn lượt ghi đúng; lượt âm hoặc hạn không dương bị từ chối', () {
      final v = LinkVault();
      final r = v.issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.viewer, nowUtc: t0, ttl: LinkTtl.week.duration, maxUses: 5).record;
      expect(r.expiresAtUtc, t0.add(const Duration(days: 7)));
      expect((r.maxUses, r.uses), (5, 0));
      expect(() => v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, maxUses: -1), throwsArgumentError);
      expect(() => v.issue(kind: LinkKind.event, targetId: 'e', nowUtc: t0, ttl: Duration.zero), throwsArgumentError);
    });
    test('list lọc theo loại và mục tiêu; mã bản ghi không trùng', () {
      final v = LinkVault();
      v.issue(kind: LinkKind.event, targetId: 'e1', nowUtc: t0);
      v.issue(kind: LinkKind.event, targetId: 'e2', nowUtc: t0);
      v.issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.viewer, nowUtc: t0);
      expect(v.list(), hasLength(3));
      expect(v.list(kind: LinkKind.event), hasLength(2));
      expect(v.list(kind: LinkKind.event, targetId: 'e2'), hasLength(1));
      expect(v.list().map((r) => r.id).toSet(), hasLength(3));
    });
    test('các hạn mẫu: 24 giờ, 7 ngày, 30 ngày', () {
      expect(LinkTtl.values.map((t) => t.duration), [const Duration(hours: 24), const Duration(days: 7), const Duration(days: 30)]);
    });
  });

  group('phân tích liên kết', () {
    final code = newSecureCode(random: Random(7));
    test('nhận /i/ lời mời, /e/ sự kiện, /n/ ghi chú trên đúng tên miền (https)', () {
      expect(parseShareLink('https://$host/i/$code', host: host)!.kind, LinkKind.invite);
      expect(parseShareLink('https://$host/e/$code', host: host)!.kind, LinkKind.event);
      final n = parseShareLink('https://$host/n/$code', host: host)!;
      expect((n.kind, n.code), (LinkKind.note, code));
    });
    test('tên miền không phân biệt hoa thường, bỏ qua / cuối, ? và #', () {
      expect(parseShareLink('https://DEV.TeamNotes.Example/e/$code/', host: host)!.code, code);
      expect(parseShareLink('https://$host/e/$code?utm=zalo#x', host: host)!.code, code);
    });
    test('từ chối: http, tên miền lạ (kể cả giả mạo có chứa tên miền), mã ngắn, ký tự lạ, tiền tố lạ, thiếu mã, rác', () {
      for (final bad in [
        'http://$host/e/$code',
        'https://evil.example/e/$code',
        'https://$host.evil.example/e/$code',
        'https://evil.example/$host/e/$code',
        'https://$host/e/short',
        'https://$host/e/${code.substring(0, 21)}!',
        'https://$host/x/$code',
        'https://$host/p/$code',
        'https://$host/e/',
        'https://$host/',
        'không phải liên kết',
        '',
        'javascript:alert(1)',
        'https://$host/e/$code/extra',
      ]) {
        expect(parseShareLink(bad, host: host), isNull, reason: bad);
      }
    });
    test('linkUrl rồi parse cho lại đúng loại và mã', () {
      for (final k in LinkKind.values) {
        final t = parseShareLink(linkUrl(k, host, code), host: host)!;
        expect((t.kind, t.code), (k, code));
      }
    });
  });

  group('thẻ xem trước trong chat', () {
    test('như nhau cho mọi loại liên kết và mọi vai trò: chỉ tên app và tên miền', () {
      final p = chatPreview(host, 'Best Note');
      expect(p.title, 'Best Note');
      expect(p.domain, host);
    });
    test('không chứa gì ngoài hai trường đó (không có chỗ để lộ tiêu đề, giờ, địa điểm)', () {
      final p = chatPreview(host, 'Best Note');
      expect('${p.title}${p.domain}'.length, 'Best Note'.length + host.length);
    });
  });

  group('lời nhắn kèm không nêu tên không gian', () {
    test('có tên (không phân biệt hoa thường và dấu) thì bị chặn', () {
      expect(messageLeaksWorkspace('Vào Studio Hoa Mai nhé', 'Studio Hoa Mai'), isTrue);
      expect(messageLeaksWorkspace('vào STUDIO hoa MAI nhé', 'Studio Hoa Mai'), isTrue);
      expect(messageLeaksWorkspace('Vào nhóm Hoa Mai', 'Hoa Mại'), isTrue);
    });
    test('không nêu tên thì được; tên rỗng thì không chặn gì', () {
      expect(messageLeaksWorkspace('Vào nhóm mình nhé, link hết hạn sau 24 giờ', 'Studio Hoa Mai'), isFalse);
      expect(messageLeaksWorkspace('bất kỳ', ''), isFalse);
      expect(messageLeaksWorkspace('', 'Studio Hoa Mai'), isFalse);
    });
  });
}
