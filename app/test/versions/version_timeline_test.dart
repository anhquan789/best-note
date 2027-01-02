import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q140: hàm thuần của dòng thời gian lịch sử phiên bản: nhóm theo ngày (giờ người xem), bộ đếm thêm/xóa, lọc bản đặt tên.
void main() {
  final h = FakeVersionsRepository.sampleHistory('n1'); // 5 bản, cách nhau 5 giờ từ 01/12 09:00 UTC

  group('groupVersionsByDay', () {
    test('giờ Việt Nam (UTC+7): hai ngày, ngày mới trước, trong ngày bản mới trước', () {
      final g = groupVersionsByDay(h, tz: 'Asia/Ho_Chi_Minh');
      expect(g.map((d) => d.day), [DateTime(2026, 12, 2), DateTime(2026, 12, 1)]);
      expect(g[0].versions.map((v) => v.id), ['n1-v5', 'n1-v4', 'n1-v3']);
      expect(g[1].versions.map((v) => v.id), ['n1-v2', 'n1-v1']);
    });
    test('đổi múi giờ đổi ranh giới ngày: UTC chia khác (v3 vẫn ở ngày 1)', () {
      final g = groupVersionsByDay(h, tz: 'UTC');
      expect(g.map((d) => d.day), [DateTime(2026, 12, 2), DateTime(2026, 12, 1)]);
      expect(g[0].versions.map((v) => v.id), ['n1-v5', 'n1-v4']);
      expect(g[1].versions.map((v) => v.id), ['n1-v3', 'n1-v2', 'n1-v1']);
    });
    test('danh sách rỗng: không nhóm nào; không sửa danh sách gốc', () {
      expect(groupVersionsByDay(const [], tz: 'UTC'), isEmpty);
      final copy = [...h];
      groupVersionsByDay(h, tz: 'UTC');
      expect(h.map((v) => v.id), copy.map((v) => v.id));
    });
  });

  group('versionDeltas', () {
    test('bản đầu: số khối là phần thêm, không xóa', () {
      final d = versionDeltas(h);
      expect(d['n1-v1'], (added: 2, removed: 0));
    });
    test('các bản sau: số khối thêm và xóa so với bản liền trước (theo thời gian, không theo thứ tự đưa vào)', () {
      final d = versionDeltas(h.reversed.toList());
      expect(d['n1-v2'], (added: 1, removed: 0), reason: 'thêm khối việc');
      expect(d['n1-v3'], (added: 0, removed: 0), reason: 'chỉ sửa chữ');
      expect(d['n1-v4'], (added: 1, removed: 0), reason: 'thêm đoạn p2');
      expect(d['n1-v5'], (added: 0, removed: 1), reason: 'bỏ đoạn p1');
    });
    test('rỗng thì rỗng', () => expect(versionDeltas(const []), isEmpty));
  });

  group('namedOnly', () {
    test('chỉ giữ bản có tên, giữ thứ tự', () {
      final named = renameVersion(h, 'n1-v2', 'Bản gửi khách')!;
      expect(namedOnly(named).map((v) => v.id), ['n1-v2']);
      expect(namedOnly(h), isEmpty);
    });
  });
}
