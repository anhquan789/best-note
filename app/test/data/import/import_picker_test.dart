import 'dart:io';

import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q283: đọc tệp đã chọn (bộ chọn chép tệp vào kho đính kèm, đọc xong phải xóa bản chép).
class _Picker implements FilePickerService {
  _Picker(this.next);
  final PickedFile? next;
  @override
  Future<PickedFile?> pickFile() async => next;
  @override
  Future<List<PickedFile>> pickImages() async => const [];
  @override
  Future<PickedFile?> takePhoto() async => null;
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('import'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<PickedImport?> pick(PickedFile? f) {
    final c = ProviderContainer(overrides: [filePickerProvider.overrideWithValue(_Picker(f))]);
    addTearDown(c.dispose);
    return c.read(importPickerProvider)();
  }

  File copy(String text) => File('${dir.path}/a.md')..writeAsStringSync(text);

  test('đọc được tệp và xóa bản chép', () async {
    final f = copy('# x');
    final got = await pick(PickedFile(name: 'a.md', sizeBytes: 3, path: f.path));
    expect((got!.name, String.fromCharCodes(got.bytes)), ('a.md', '# x'));
    expect(f.existsSync(), isFalse);
  });

  test('quá cỡ: báo lỗi, không đọc, vẫn xóa bản chép', () async {
    final f = copy('x');
    await expectLater(pick(PickedFile(name: 'a.md', sizeBytes: maxImportBytes + 1, path: f.path)), throwsA(isA<ImportException>().having((e) => e.error, 'error', ImportError.tooLarge)));
    expect(f.existsSync(), isFalse);
  });

  test('hủy chọn: null; bộ chọn không cho đường dẫn: báo không đọc được', () async {
    expect(await pick(null), isNull);
    await expectLater(pick(const PickedFile(name: 'a.md', sizeBytes: 1)), throwsA(isA<ImportException>()));
  });
}
