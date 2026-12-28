import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q372: chữ trợ giúp, câu hỏi thường gặp, điều khoản và dòng phụ trong Cài đặt chỉ hứa điều bản phát hành làm được.
/// (1) Mọi đường dẫn "Cài đặt › A › B" trong chữ phải trỏ tới mục có thật và hiện ở bản phát hành.
/// (2) Dòng phụ của nhóm/mục trong Cài đặt không nhắc mục bị ẩn ở bản phát hành (thiết bị đã đăng nhập, Lịch Google, báo cáo lạm dụng gửi được, "dữ liệu của tôi").
/// Bảng đối chiếu từng câu: docs/features/help-copy-truth/README.md.

/// Mục có trong danh mục nhưng ẩn hoặc chưa dùng được ở bản phát hành: không được dùng làm đích của một đường dẫn trong chữ.
const hiddenInRelease = {'Plan', 'Devices', 'Gcal', 'ImeLab', 'MergeLab', 'DayDone', 'Report'};

/// Chuỗi có dấu "›" nhưng không phải đường dẫn trong app (đường dẫn trong cài đặt của hệ điều hành).
const notAppPaths = {'notifFlowDeniedStep2'};

Map<String, String> load(String lang) => {
      for (final e in (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>).entries)
        if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String,
    };

void main() {
  for (final lang in ['vi', 'en', 'ja']) {
    final arb = load(lang);
    final titles = <String>{
      arb['settingsTitle']!,
      arb['settingsRegionFirstDay']!,
      arb['settingsDeleteAccount']!,
      arb['settingsSyncTitle']!, // hàng "Đồng bộ" ở thẻ hồ sơ đầu Cài đặt
      for (final e in arb.entries)
        if (RegExp(r'^settingsCat(Group|Item)([A-Za-z0-9]+)Title$').hasMatch(e.key) && !hiddenInRelease.contains(RegExp(r'^settingsCat(?:Group|Item)([A-Za-z0-9]+)Title$').firstMatch(e.key)!.group(1)!)) e.value,
    };

    test('$lang: đường dẫn "A › B" trong chữ trỏ tới mục có thật ở bản phát hành', () {
      final bad = <String>[];
      for (final e in arb.entries) {
        if (!e.value.contains('›') || notAppPaths.contains(e.key)) continue;
        final seg = [for (final s in e.value.split('›')) s.trim()];
        for (var i = 0; i < seg.length; i++) {
          final s = seg[i];
          final ok = titles.any((t) => i == 0 ? s.endsWith(t) : (i == seg.length - 1 ? s.startsWith(t) : s == t));
          if (!ok) bad.add('${e.key}: "$s" không phải tên mục ở bản phát hành (${e.value})');
        }
      }
      expect(bad, isEmpty);
    });
  }

  final hiddenClaims = {
    'vi': RegExp('thiết bị đã đăng nhập|lịch google|báo cáo lạm dụng|dữ liệu của tôi|tải về hoặc xóa|liên hệ', caseSensitive: false),
    'en': RegExp('signed-in devices|google calendar|report abuse|my data|download or delete|contact', caseSensitive: false),
    'ja': RegExp('サインイン済みの端末|Googleカレンダー|不正の報告|自分のデータ|ダウンロード、削除|問い合わせ|サポートへの連絡', caseSensitive: false),
  };
  for (final lang in ['vi', 'en', 'ja']) {
    test('$lang: dòng phụ trong Cài đặt không nhắc mục bị ẩn hay chưa có ở bản phát hành', () {
      final arb = load(lang);
      final keys = ['settingsCatGroupAccountDesc', 'settingsCatGroupCalendarDesc', 'settingsCatGroupHelpDesc', 'settingsCatGroupPrivacyDesc', 'settingsCatItemPrivacyDesc', 'settingsCatItemPrivacyTitle', 'settingsCatItemHelpDesc'];
      final bad = [for (final k in keys) if (hiddenClaims[lang]!.hasMatch(arb[k]!)) '$k: ${arb[k]}'];
      expect(bad, isEmpty);
    });
  }
}
