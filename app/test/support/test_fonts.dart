import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Nạp Roboto từ Flutter SDK để test dùng font thật thay cho Ahem (Ahem rộng bất thường nên tràn chữ giả).
/// Roboto là font mặc định của theme trên Android; nếu thiếu thì dừng test chứ không âm thầm quay về Ahem.
Future<void> loadTestFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    fail('Thiếu biến môi trường FLUTTER_ROOT, không nạp được Roboto. Chạy test bằng `flutter test`.');
  }
  final dir = '$root/bin/cache/artifacts/material_fonts';
  // Trọng số (300…900) do chính file font khai báo.
  const files = ['Roboto-Light.ttf', 'Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf'];
  final loader = FontLoader('Roboto');
  for (final f in files) {
    loader.addFont(_read('$dir/$f'));
  }
  await loader.load();
}

Future<ByteData> _read(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(bytes);
}
