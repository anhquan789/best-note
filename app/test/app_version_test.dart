import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/features/settings/release_notes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// "0.1.0+1" trong pubspec.yaml → ("0.1.0", "1").
(String, String) pubspecVersion() {
  final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
  final raw = line.substring('version:'.length).trim().split('#').first.trim();
  final parts = raw.split('+');
  return (parts.first, parts.length > 1 ? parts[1] : '');
}

void main() {
  test('phiên bản trong app khớp pubspec.yaml (không lệch giữa hai nguồn)', () {
    final (v, b) = pubspecVersion();
    expect(appVersion, v);
    expect(appBuild, b);
  });

  test('appInfoProvider mặc định dùng đúng phiên bản và bản dựng của app', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final info = c.read(appInfoProvider);
    expect(info.version, appVersion);
    expect(info.build, appBuild);
    expect(info.label, '$appVersion ($appBuild)');
  });

  test('phiên bản đang phát hành là 0.1.0 và là bản mới nhất trong "Có gì mới"', () {
    expect(appVersion, '0.1.0');
    expect(releaseNotes.first.version, appVersion);
  });
}
