import 'package:flutter/foundation.dart' show FlutterError;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Golden sinh trên macOS nhưng CI chạy Linux: khử răng cưa khác nhau vài điểm ảnh.
/// Cho phép lệch tới [tolerance] (tỉ lệ điểm ảnh) trước khi báo lỗi.
const double tolerance = 0.005;

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    if (!result.passed && result.diffPercent > tolerance * 100) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    }
    return true;
  }
}

void useTolerantGoldenComparator() {
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(Uri.parse('${current.basedir}/golden_placeholder.dart'));
  }
}
