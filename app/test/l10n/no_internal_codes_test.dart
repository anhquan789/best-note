import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q227 (#606): chữ người dùng thấy không chứa mã nội bộ (G1, GQ-, CS-, SCR-, FR-/NFR-, số việc Q).
final internalCode = RegExp(r'(?<![A-Za-z])(G[1-9]\b|GQ-\d|CS-\d|SCR-|N?FR-\d|Q\d{2,3}\b)');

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
