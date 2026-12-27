import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q227 (#606), Q367: chữ người dùng thấy không chứa mã nội bộ (G1, O-00, GQ-, CS-, SCR-, FR-/NFR-, WP-, số việc Q hay T, D-000, TODO).
final internalCode = RegExp(r'(?<![A-Za-z])(G[1-9]\b|O-\d{2}\b|GQ-\d|CS-\d|SCR-|WP-|N?FR-\d|[QT]\d{2,3}\b|D-\d{3}\b|TODO)');

/// Hai dòng "Đề xuất …" chỉ dựng ở bản debug (`!releaseModeProvider`); release không hiện được kiểm ở
/// `test/release/internal_codes_release_test.dart`.
const debugOnly = {'settingsM2QuickProposal', 'settingsM2SetupProposal'};

void main() {
  for (final lang in ['vi', 'en', 'ja']) {
    test('app_$lang.arb không lộ mã nội bộ', () {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      final found = [
        for (final e in arb.entries)
          if (!e.key.startsWith('@') && !debugOnly.contains(e.key) && e.value is String && internalCode.hasMatch(e.value as String)) '${e.key}: ${e.value}',
      ];
      expect(found, isEmpty);
    });
  }
}
