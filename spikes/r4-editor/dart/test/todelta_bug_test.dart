import 'package:test/test.dart';
import 'package:yjs_dart/yjs_dart.dart';

void main() {
  // Ghi lại lỗi của thư viện để biết khi nào bản mới sửa xong (test này sẽ đỏ lúc đó).
  test('yjs_dart 1.1.15: YText.toDelta() không snapshot bị sập', () {
    final text = Doc().getText('t')!..insert(0, 'xin chào');
    expect(text.toString(), 'xin chào');
    expect(text.toDelta, throwsA(isA<NoSuchMethodError>()));
  });
}
