import 'dart:ui' show Locale;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/fake/fake_presence_gateway.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/presence/presence.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

Member m(String id, String name, {WorkspaceRole role = WorkspaceRole.editor}) => Member(id: id, name: name, initial: name.substring(0, 1), colorIndex: 0, role: role);

final members = [m('u1', 'Quân', role: WorkspaceRole.owner), m('u2', 'Linh'), m('u3', 'Hà'), m('u4', 'Minh'), m('u5', 'Sato'), m('u6', 'Tuấn')];

/// SCR-EDIT-PRESENCE: ai đang xem ghi chú.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  group('resolveViewers', () {
    test('mình luôn đứng đầu (kể cả khi cổng không liệt kê mình), rồi người đang gõ, rồi người đang xem', () {
      final v = resolveViewers(const [PresenceEntry('u4', PresenceActivity.viewing), PresenceEntry('u3', PresenceActivity.typing), PresenceEntry('u2', PresenceActivity.viewing)], members, meId: 'u1');
      expect(v.map((x) => x.member.id).toList(), ['u1', 'u3', 'u4', 'u2']);
      expect(v.first.isMe, isTrue);
      expect(v.where((x) => x.isMe).length, 1);
    });

    test('mình có trong danh sách của cổng thì không bị đếm hai lần', () {
      final v = resolveViewers(const [PresenceEntry('u1', PresenceActivity.typing), PresenceEntry('u2', PresenceActivity.viewing)], members, meId: 'u1');
      expect(v.map((x) => x.member.id).toList(), ['u1', 'u2']);
    });

    test('người không còn trong không gian bị bỏ; trùng chỉ lấy một lần (ưu tiên đang gõ)', () {
      final v = resolveViewers(const [PresenceEntry('ghost', PresenceActivity.viewing), PresenceEntry('u2', PresenceActivity.viewing), PresenceEntry('u2', PresenceActivity.typing)], members, meId: 'u1');
      expect(v.map((x) => x.member.id).toList(), ['u1', 'u2']);
      expect(v.last.activity, PresenceActivity.typing);
    });

    test('không ai khác thì chỉ có mình', () => expect(resolveViewers(const [], members, meId: 'u1').map((x) => x.member.id), ['u1']));
  });

  group('summarize: tối đa 3 hình đại diện + "+N"', () {
    List<PresenceViewer> many(int n) => [for (var i = 0; i < n; i++) PresenceViewer(member: m('x$i', 'N$i'), activity: PresenceActivity.viewing, isMe: i == 0)];

    test('1–3 người: hiện đủ, không có +N', () {
      for (final n in [1, 2, 3]) {
        final s = summarize(many(n));
        expect((s.avatars.length, s.extra, s.total), (n, 0, n));
      }
    });
    test('nhiều người: 3 hình + số còn lại', () {
      final s = summarize(many(9));
      expect((s.avatars.length, s.extra, s.total), (3, 6, 9));
      expect(s.avatars.first.isMe, isTrue);
    });
    test('mặc định mốc tối đa là 3', () => expect(maxPresenceAvatars, 3));
  });

  group('quyền hiển thị', () {
    test('ngoại tuyến hoặc ghi chú đang khóa: không hiện ai (và không báo lỗi)', () {
      expect(presenceVisible(offline: true, locked: false), isFalse);
      expect(presenceVisible(offline: false, locked: true), isFalse);
      expect(presenceVisible(offline: true, locked: true), isFalse);
      expect(presenceVisible(offline: false, locked: false), isTrue);
    });

    test('nhãn đọc cho trình đọc màn hình nêu tên (tối đa 3) và số người còn lại', () {
      final s = summarize([for (var i = 0; i < 5; i++) PresenceViewer(member: m('x$i', 'Tên$i'), activity: PresenceActivity.viewing, isMe: i == 0)]);
      final label = vi.presenceLabelText(s, meLabel: 'Bạn');
      expect(label, contains('Bạn'));
      expect(label, contains('Tên1'));
      expect(label, contains('2'));
      expect(label, isNot(contains('Tên4')), reason: 'người ngoài 3 hình chỉ được đếm, không nêu tên ở nhãn gọn');
    });
  });

  group('FakePresenceGateway', () {
    test('phát danh sách hiện tại rồi các thay đổi sau', () async {
      final g = FakePresenceGateway();
      g.set('n1', const [PresenceEntry('u2', PresenceActivity.viewing)]);
      final out = <int>[];
      final sub = g.watch('n1').listen((e) => out.add(e.length));
      await Future<void>.delayed(Duration.zero);
      g.set('n1', const [PresenceEntry('u2', PresenceActivity.viewing), PresenceEntry('u3', PresenceActivity.typing)]);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(out, [1, 2]);
    });
    test('ghi chú khác không lẫn', () async {
      final g = FakePresenceGateway()..set('a', const [PresenceEntry('u2', PresenceActivity.viewing)]);
      expect(await g.watch('b').first, isEmpty);
    });
  });
}
