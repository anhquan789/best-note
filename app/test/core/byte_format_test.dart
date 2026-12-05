import 'package:best_note/core/utils/byte_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('đổi byte sang B/KB/MB/GB, một chữ số thập phân (dấu phẩy kiểu Việt)', () {
    final cases = <int, String>{
      0: '0 B',
      1: '1 B',
      1023: '1023 B',
      1024: '1,0 KB',
      1536: '1,5 KB',
      1048575: '1024,0 KB',
      1048576: '1,0 MB',
      5767168: '5,5 MB',
      1073741824: '1,0 GB',
      3221225472: '3,0 GB',
    };
    cases.forEach((n, s) => expect(formatBytes(n), s, reason: '$n'));
  });

  test('làm tròn lên khi phần thập phân ≥ .05; số âm coi như 0', () {
    expect(formatBytes(2048 + 52), '2,1 KB');
    expect(formatBytes(2048 + 50), '2,0 KB');
    expect(formatBytes(-5), '0 B');
  });
}
