import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

/// Ngưỡng chặt cho golden sinh trên CI (ubuntu, cùng bản Flutter): tỉ lệ điểm ảnh (0–1) được phép lệch.
/// 0,5% đủ cho khử răng cưa còn sót, đủ nhỏ để bắt chữ/khối đổi chỗ.
const double goldenTolerance = 0.005;

/// Golden cũ chưa sinh lại trên CI: mỗi ảnh một ngưỡng riêng (đơn vị %, đo thật trên CI + biên nhỏ).
/// Danh sách chỉ được co lại (xem `tool/golden_legacy_guard.py` và `golden_legacy_test.dart`).
const String goldenLegacyPath = 'test/support/golden_legacy.json';

Map<String, double> loadGoldenLegacy([String path = goldenLegacyPath]) {
  final file = File(path);
  if (!file.existsSync()) return const {};
  final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return {for (final e in raw.entries) e.key: (e.value as num).toDouble()};
}

/// Khóa của ảnh golden: đường dẫn tính từ thư mục `test/` (ví dụ `calendar/goldens/a.png`).
String goldenKey(Uri basedir, Uri golden) {
  final path = basedir.resolveUri(golden).path;
  final i = path.lastIndexOf('/test/');
  return i < 0 ? golden.path : path.substring(i + '/test/'.length);
}

class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile, {Map<String, double>? legacy}) : legacy = legacy ?? loadGoldenLegacy();

  /// Khóa ảnh → ngưỡng riêng (%) của golden cũ.
  final Map<String, double> legacy;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    final key = goldenKey(basedir, golden);
    final limit = legacy[key];
    // diffPercent là tỉ lệ 0–1 (không phải %), nên so thẳng với ngưỡng dạng tỉ lệ.
    final allowed = limit == null ? goldenTolerance : limit / 100;
    if (!result.passed && result.diffPercent > allowed) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(limit == null
          ? error
          : 'Golden cũ $key lệch ${(result.diffPercent * 100).toStringAsFixed(2)}% > ngưỡng riêng $limit%.\n$error');
    }
    // Bánh cóc: ảnh đã khớp ngặt (sinh lại trên CI) mà còn nằm trong danh sách cũ thì phải xóa khỏi danh sách.
    if (limit != null && result.diffPercent <= goldenTolerance) {
      throw FlutterError('Golden $key đã khớp ngặt (${(result.diffPercent * 100).toStringAsFixed(2)}% <= ${goldenTolerance * 100}%): '
          'xóa nó khỏi $goldenLegacyPath.');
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
