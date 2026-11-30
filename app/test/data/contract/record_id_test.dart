import 'package:best_note/data/drift/record_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('newRecordId đúng dạng UUID v4 và không trùng', () {
    final re = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    final ids = {for (var i = 0; i < 500; i++) newRecordId()};
    expect(ids.length, 500);
    expect(ids.every(re.hasMatch), isTrue);
  });
}
