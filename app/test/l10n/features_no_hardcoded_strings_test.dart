import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Chữ có dấu tiếng Việt hoặc chữ Nhật.
final _text = RegExp(r"[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ぀-ヿ一-鿿]");

/// Các dòng CODE (bỏ dòng chú thích) có chuỗi cứng chứa chữ có dấu/chữ Nhật.
List<String> hardcodedStrings(String src) {
  final out = <String>[];
  final lines = src.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final t = lines[i].trimLeft();
    if (t.startsWith('//')) continue;
    // bỏ phần chú thích cuối dòng nếu nằm ngoài chuỗi (xấp xỉ: tìm " // " sau khi đã đóng hết dấu nháy)
    var code = lines[i];
    final idx = code.indexOf(' // ');
    if (idx >= 0 && RegExp("'").allMatches(code.substring(0, idx)).length.isEven) code = code.substring(0, idx);
    if (RegExp(r"'[^']*" + _text.pattern + r"[^']*'").hasMatch(code)) out.add('${i + 1}: ${lines[i].trim()}');
  }
  return out;
}

/// Ngoại lệ có chủ đích: dữ liệu mặc định được tạo ra (không phải chữ giao diện). Mỗi mục kèm lý do.
const _allowed = {
  'quick_note_logic.dart': 'tên mặc định của ghi chú nhanh được LƯU vào dữ liệu (không phải chữ giao diện)',
  'merge_lab_page.dart': 'nội dung ghi chú mẫu của màn thử gộp là dữ liệu minh họa, không phải chữ giao diện',
  'settings_page.dart': 'tên ngôn ngữ viết bằng chính ngôn ngữ đó (Tiếng Việt, English, 日本語) để người dùng nhận ra khi đang lạc ngôn ngữ',
  'language_page.dart': 'tên ngôn ngữ viết bằng chính ngôn ngữ đó, như trên',
  'setup_page.dart': 'tên ngôn ngữ viết bằng chính ngôn ngữ đó, như trên',
  'repeat_text.dart': 'câu mô tả luật lặp đã có đủ vi/en/ja qua pick() theo ngôn ngữ của CalendarLabels (không có BuildContext); gộp vào ARB ở lát sau',
};

void main() {
  test('bộ dò: bắt chuỗi cứng có dấu, bỏ qua chú thích và chuỗi không có chữ cần dịch', () {
    expect(hardcodedStrings("Text('Ghi chú')\nText('日本語')").length, 2);
    expect(hardcodedStrings("// Ghi chú ở chú thích\nfinal a = 'abc'; // Ghi chú cuối dòng\nText(context.l10n.x)"), isEmpty);
  });

  // WP-18 lát 2 + lát 3 (phần Gói, Thông báo, Chia sẻ): các nhóm này không còn chuỗi cứng, mọi chữ nằm trong ARB.
  // Cài đặt còn lại và Quyền riêng tư/Đồng bộ chuyển ở lát sau, nên chưa quét ở đây.
  for (final dir in ['lib/features/notes', 'lib/features/calendar', 'lib/features/plans', 'lib/features/notifications', 'lib/features/links']) {
    final files = [for (final f in Directory(dir).listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
    test('có tệp để kiểm ở $dir', () => expect(files, isNotEmpty));
    for (final f in files) {
      final name = f.path.split('/').last;
      if (_allowed.containsKey(name)) continue;
      test('${f.path} không còn chuỗi cứng', () => expect(hardcodedStrings(f.readAsStringSync()), isEmpty));
    }
  }

  // Chia sẻ: các tệp dùng chung nằm ngoài thư mục feature.
  for (final path in ['lib/core/widgets/share_note_sheet.dart', 'lib/core/widgets/share_event_sheet.dart', 'lib/core/widgets/link_preview.dart', 'lib/features/members/invite_link_page.dart', 'lib/data/notifications/inbox.dart', 'lib/data/reminders/event_reminders.dart', 'lib/data/reminders/reminder_coordinator.dart']) {
    test('$path không còn chuỗi cứng', () => expect(hardcodedStrings(File(path).readAsStringSync()), isEmpty));
  }
  for (final gone in ['lib/core/widgets/share_strings.dart', 'lib/core/widgets/link_share_strings.dart', 'lib/features/plans/plan_strings.dart', 'lib/features/notifications/notifications_strings.dart']) {
    test('lớp chuỗi cũ $gone đã bỏ (chữ nằm trong ARB)', () => expect(File(gone).existsSync(), isFalse));
  }

  // WP-18 lát 3 (phần Cài đặt, đợt 1): các màn đã chuyển và ba lớp chuỗi cũ đã bỏ. Phần còn lại của Cài đặt chuyển ở PR sau.
  const settingsDone = ['about_page', 'account_page', 'app_lock_page', 'appearance_page', 'calendar_settings_page', 'ime_lab_page', 'merge_lab_page', 'notification_settings_page', 'reach_page', 'region_page', 'setup_page', 'settings_page', 'storage_page', 'sync_settings_page', 'text_size_page', 'usage_page', 'whats_new_page', 'language_page', 'layout_page', 'offline_prefs_page', 'scopes_page', 'settings_catalog'];
  for (final name in settingsDone) {
    if (_allowed.containsKey('$name.dart')) continue;
    test('lib/features/settings/$name.dart không còn chuỗi cứng', () => expect(hardcodedStrings(File('lib/features/settings/$name.dart').readAsStringSync()), isEmpty));
  }
  for (final gone in ['settings_strings', 'settings_reach_strings', 'edit_sim_strings', 'settings_more_strings']) {
    test('lớp chuỗi cũ settings/$gone.dart đã bỏ', () => expect(File('lib/features/settings/$gone.dart').existsSync(), isFalse));
  }
}
