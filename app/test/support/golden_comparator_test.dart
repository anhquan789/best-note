import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

import 'golden_comparator.dart';

/// Ảnh 100x100: nền đặc, [paintedRows] hàng trên cùng tô màu khác.
Future<Uint8List> _image(int paintedRows) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(const ui.Rect.fromLTWH(0, 0, 100, 100), ui.Paint()..color = const ui.Color(0xFFFFFFFF));
  if (paintedRows > 0) {
    canvas.drawRect(ui.Rect.fromLTWH(0, 0, 100, paintedRows.toDouble()), ui.Paint()..color = const ui.Color(0xFF000000));
  }
  final image = await recorder.endRecording().toImage(100, 100);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  late Directory dir;
  late Uint8List baseline;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('golden_cmp_');
    baseline = (await _image(0));
    File('${dir.path}/base.png').writeAsBytesSync(baseline);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  TolerantComparator comparator([Map<String, double> legacy = const {}]) =>
      TolerantComparator(Uri.parse('${dir.uri}placeholder_test.dart'), legacy: legacy);

  test('ngưỡng chặt là 0,5% (tỉ lệ 0,005, không phải 50%)', () {
    expect(goldenTolerance, 0.005);
  });

  test('ảnh giống hệt thì đạt', () async {
    expect(await comparator().compare(baseline, Uri.parse('base.png')), isTrue);
  });

  test('ảnh lệch khoảng 5% phải báo lỗi', () async {
    final changed = await _image(5); // 5 hàng / 100 = 5% điểm ảnh
    expect(
      () => comparator().compare(changed, Uri.parse('base.png')),
      throwsA(isA<FlutterError>()),
    );
  });

  group('golden cũ (danh sách ngoại lệ)', () {
    test('ảnh cũ lệch 5% nhưng ngưỡng riêng 8% thì đạt', () async {
      final changed = await _image(5);
      expect(await comparator({'base.png': 8}).compare(changed, Uri.parse('base.png')), isTrue);
    });

    test('ảnh cũ lệch quá ngưỡng riêng thì đỏ', () async {
      final changed = await _image(5);
      expect(() => comparator({'base.png': 3}).compare(changed, Uri.parse('base.png')), throwsA(isA<FlutterError>()));
    });

    test('ảnh cũ đã khớp ngặt mà còn trong danh sách thì báo phải xóa (bánh cóc)', () async {
      expect(
        () => comparator({'base.png': 3}).compare(baseline, Uri.parse('base.png')),
        throwsA(isA<FlutterError>().having((e) => e.message, 'message', contains('golden_legacy.json'))),
      );
    });

    test('ảnh không có trong danh sách luôn dùng ngưỡng chặt', () async {
      final changed = await _image(5);
      expect(() => comparator({'khac.png': 50}).compare(changed, Uri.parse('base.png')), throwsA(isA<FlutterError>()));
    });
  });

  test('goldenKey lấy đường dẫn từ thư mục test/', () {
    expect(goldenKey(Uri.parse('file:///x/app/test/calendar/'), Uri.parse('goldens/a.png')), 'calendar/goldens/a.png');
  });
}
