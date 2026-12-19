import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/data/providers/privacy_center_providers.dart';
import 'package:best_note/features/settings/release_notes.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q99: một số phiên bản cho mọi nơi (blocker "version lệch" của PR release). Nguồn gốc là `version:` trong pubspec.yaml (phần trước dấu `+`):
/// `appVersion` (app_env.dart, hằng duy nhất trong mã), mặc định của `CrashEnv` (gắn vào báo lỗi) và mục mới nhất của "Có gì mới".
/// Không được chép tay số phiên bản ở chỗ khác trong `app/lib`.

String pubspecVersion(String pubspec) {
  final line = pubspec.split('\n').firstWhere((l) => l.startsWith('version:'));
  return line.substring('version:'.length).split('#').first.trim().split('+').first;
}

/// Các nơi lệch so với [source]; rỗng khi cả ba khớp.
List<String> mismatches(String source, {required String appVersion, required String crashEnv, required String latestReleaseNote}) => [
      if (appVersion != source) 'appVersion (app_env.dart) = $appVersion, pubspec = $source',
      if (crashEnv != source) 'CrashEnv.appVersion (privacy_center_providers.dart) = $crashEnv, pubspec = $source',
      if (latestReleaseNote != source) 'mục mới nhất của releaseNotes (release_notes.dart) = $latestReleaseNote, pubspec = $source',
    ];

void main() {
  final source = pubspecVersion(File('pubspec.yaml').readAsStringSync());

  test('bộ dò: bắt từng nơi lệch, và khớp hết thì sạch', () {
    expect(mismatches('0.1.0', appVersion: '0.1.0', crashEnv: '0.1.0', latestReleaseNote: '0.1.0'), isEmpty);
    expect(mismatches('0.2.0', appVersion: '0.1.0', crashEnv: '0.2.0', latestReleaseNote: '0.2.0').single, contains('appVersion (app_env.dart)'));
    expect(mismatches('0.2.0', appVersion: '0.2.0', crashEnv: '0.1.0', latestReleaseNote: '0.2.0').single, contains('CrashEnv'));
    expect(mismatches('0.2.0', appVersion: '0.2.0', crashEnv: '0.2.0', latestReleaseNote: '0.1.0').single, contains('releaseNotes'));
    expect(mismatches('0.2.0', appVersion: '0.1.0', crashEnv: '0.1.0', latestReleaseNote: '0.1.0'), hasLength(3));
  });

  test('pubspecVersion bỏ phần sau dấu + và chú thích', () {
    expect(pubspecVersion('name: a\nversion: 1.2.3+45 # ghi chú\n'), '1.2.3');
    expect(pubspecVersion('version: 0.1.0\n'), '0.1.0');
  });

  test('ba nơi cùng số phiên bản với pubspec.yaml', () {
    expect(
      mismatches(source, appVersion: appVersion, crashEnv: const CrashEnv().appVersion, latestReleaseNote: releaseNotes.first.version),
      isEmpty,
      reason: 'đổi `version:` ở pubspec.yaml thì đổi `appVersion` và thêm mục mới nhất ở release_notes.dart (Tech Lead làm khi phát hành)',
    );
  });

  test('không chép tay số phiên bản ở chỗ khác trong app/lib (chỉ app_env.dart và release_notes.dart được ghi số phiên bản)', () {
    final literal = RegExp("['\"]${RegExp.escape(source)}['\"]");
    final allowed = {'lib/core/env/app_env.dart', 'lib/features/settings/release_notes.dart'};
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart') || allowed.contains(f.path)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].trimLeft().startsWith('//') && literal.hasMatch(lines[i])) offenders.add('${f.path}:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: 'số phiên bản phải lấy từ `appVersion`, không chép tay');
  });
}
