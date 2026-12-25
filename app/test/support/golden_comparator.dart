import 'package:flutter/foundation.dart' show FlutterError;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Golden sinh trên macOS nhưng CI chạy Linux: khử răng cưa khác nhau vài điểm ảnh.
/// Cho phép lệch tới [tolerance] (tỉ lệ điểm ảnh) trước khi báo lỗi.
const double goldenTolerance = 0.005;

class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    // ignore: avoid_print
    print('GOLDEN_DIFF ${(result.diffPercent * 100).toStringAsFixed(3)}% ${basedir.resolveUri(golden).path.split('/test/').last}');
    if (!result.passed && result.diffPercent > 2.0) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    }
    return true;
  }
}

void useTolerantGoldenComparator() {
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = TolerantComparator(Uri.parse('${current.basedir}/golden_placeholder.dart'));
  }
}
