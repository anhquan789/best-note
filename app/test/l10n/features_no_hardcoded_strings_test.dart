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
    if (lines[i].contains("replaceAll('đ', 'd')")) continue; // chuẩn hóa để so khớp không dấu, không phải chữ giao diện
    // bỏ phần chú thích cuối dòng nếu nằm ngoài chuỗi (xấp xỉ: tìm " // " sau khi đã đóng hết dấu nháy)
    var code = lines[i];
    final idx = code.indexOf(' // ');
    if (idx >= 0 && RegExp("'").allMatches(code.substring(0, idx)).length.isEven) code = code.substring(0, idx);
    // Chuỗi nháy đơn hoặc nháy kép có chữ có dấu/chữ Nhật.
    if (RegExp(r"'[^']*" + _text.pattern + r"[^']*'").hasMatch(code) || RegExp(r'"[^"]*' + _text.pattern + r'[^"]*"').hasMatch(code)) out.add('${i + 1}: ${lines[i].trim()}');
  }
  return out;
}

/// Ngoại lệ có chủ đích: dữ liệu mặc định được tạo ra (không phải chữ giao diện). Mỗi mục kèm lý do.
const _allowed = {
  'quick_note_logic.dart': 'tên mặc định của ghi chú nhanh được LƯU vào dữ liệu (không phải chữ giao diện)',
  'merge_lab_page.dart': 'nội dung ghi chú mẫu của màn thử gộp là dữ liệu minh họa, không phải chữ giao diện',
};

/// Tên ngôn ngữ viết bằng chính ngôn ngữ đó ("Tiếng Việt", "English", "日本語") để người dùng nhận ra khi đang lạc ngôn ngữ:
/// chỉ miễn đúng dòng chứa tên đó, không miễn cả tệp.
const _selfNameFiles = {'settings_page.dart', 'language_page.dart', 'setup_page.dart', 'welcome_page.dart', 'profile_page.dart', 'settings_l10n.dart'};
List<String> _scan(String name, String src) => [for (final l in hardcodedStrings(src)) if (!(_selfNameFiles.contains(name) && (l.contains("'Tiếng Việt'") || l.contains("'日本語'")))) l];

void main() {
  test('bộ dò: bắt chuỗi cứng có dấu, bỏ qua chú thích và chuỗi không có chữ cần dịch', () {
    expect(hardcodedStrings("Text('Ghi chú')\nText('日本語')").length, 2);
    expect(hardcodedStrings('Text("Ghi chú")'), hasLength(1), reason: 'bắt cả chuỗi nháy kép');
    expect(hardcodedStrings('final a = "abc";'), isEmpty);
    expect(hardcodedStrings("s.toLowerCase().replaceAll('đ', 'd');"), isEmpty, reason: 'chuẩn hóa không dấu không phải chữ giao diện');
    expect(hardcodedStrings("// Ghi chú ở chú thích\nfinal a = 'abc'; // Ghi chú cuối dòng\nText(context.l10n.x)"), isEmpty);
  });

  // WP-18 lát 2 + lát 3 (phần Gói, Thông báo, Chia sẻ): các nhóm này không còn chuỗi cứng, mọi chữ nằm trong ARB.
  // Cài đặt còn lại và Quyền riêng tư/Đồng bộ chuyển ở lát sau, nên chưa quét ở đây.
  for (final dir in ['lib/features', 'lib/core/widgets']) {
    final files = [for (final f in Directory(dir).listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
    test('có tệp để kiểm ở $dir', () => expect(files, isNotEmpty));
    for (final f in files) {
      final name = f.path.split('/').last;
      if (_allowed.containsKey(name)) continue;
      test('${f.path} không còn chuỗi cứng', () => expect(_scan(name, f.readAsStringSync()), isEmpty));
    }
  }

  // Q61 (lát 1): tầng dữ liệu của Cài đặt không còn chữ hiển thị (nhãn và giá trị nhật ký nằm ở ARB). Ngoại lệ có lý do: thông báo cho lập trình viên.
  // Q61 lát 4: vai trò, khóa lại sau của khóa ghi chú và thông báo xung đột vai trò không còn chữ ở mô hình/tầng dữ liệu.
  for (final path in ['lib/core/models/workspace_role.dart', 'lib/data/security/note_lock.dart', 'lib/data/repositories/members_repository.dart', 'lib/core/utils/note_time.dart']) {
    test('$path không còn chuỗi cứng', () => expect(hardcodedStrings(File(path).readAsStringSync()), isEmpty));
  }
  // Q61 lát 2: mẫu ghi chú có sẵn lấy chữ từ ARB.
  test('lib/data/models/builtin_templates.dart không còn chuỗi cứng', () => expect(hardcodedStrings(File('lib/data/models/builtin_templates.dart').readAsStringSync()), isEmpty));
  const dataAllowed = {'setting_scopes.dart': 'thông báo ArgumentError cho lập trình viên (không hiện cho người dùng)'};
  for (final f in Directory('lib/data/settings').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart') || dataAllowed.containsKey(f.path.split('/').last)) continue;
    test('${f.path} không còn chuỗi cứng', () => expect(hardcodedStrings(f.readAsStringSync()), isEmpty));
  }

  // Chia sẻ: các tệp dùng chung nằm ngoài thư mục feature.
  for (final path in ['lib/core/widgets/share_note_sheet.dart', 'lib/core/widgets/share_event_sheet.dart', 'lib/core/widgets/link_preview.dart', 'lib/features/members/invite_link_page.dart', 'lib/data/notifications/inbox.dart', 'lib/core/widgets/app_lock_gate.dart', 'lib/core/widgets/feature_off_notice.dart', 'lib/core/widgets/logout_sheet.dart', 'lib/core/widgets/skeleton.dart', 'lib/core/widgets/offline_no_data.dart', 'lib/core/widgets/app_open_skeleton.dart', 'lib/core/widgets/notif_permission_flow.dart', 'lib/core/widgets/connectivity_banner.dart', 'lib/core/widgets/need_network_sheet.dart', 'lib/core/widgets/series_timeline.dart', 'lib/features/workspace_admin/ws_transfer_page.dart', 'lib/features/workspace_admin/ws_leave_page.dart', 'lib/features/workspace_admin/ws_delete_page.dart', 'lib/features/workspace_admin/ws_transfer_confirm_page.dart', 'lib/features/calendar/meeting_series_page.dart', 'lib/features/editor/event_series_page.dart', 'lib/features/editor/event_previous_page.dart', 'lib/features/editor/event_deleted_card.dart', 'lib/features/editor/event_note_header.dart', 'lib/data/sync/connectivity_states.dart', 'lib/core/widgets/role_sheet.dart', 'lib/core/widgets/workspace_switcher_sheet.dart', 'lib/core/widgets/member_widgets.dart', 'lib/core/widgets/sheet_parts.dart', 'lib/core/widgets/assign_task_sheet.dart', 'lib/features/members/members_page.dart', 'lib/features/workspace_admin/ws_roles_page.dart', 'lib/features/workspace_admin/ws_settings_page.dart', 'lib/features/workspace_admin/ws_member_detail_page.dart', 'lib/data/reminders/event_reminders.dart', 'lib/data/reminders/reminder_coordinator.dart', 'lib/features/editor/note_versions_strings.dart', 'lib/features/editor/note_format_strings.dart', 'lib/features/editor/note_checkdue_strings.dart', 'lib/features/editor/note_export_strings.dart', 'lib/features/editor/note_version_widgets.dart', 'lib/features/editor/note_version_compare_page.dart', 'lib/features/editor/note_version_restore_page.dart', 'lib/features/editor/note_version_view_page.dart', 'lib/features/editor/note_version_scrub_page.dart', 'lib/features/editor/note_version_name_sheet.dart', 'lib/features/editor/note_versions_page.dart', 'lib/features/editor/note_export_page.dart', 'lib/features/editor/note_checkdue_page.dart', 'lib/features/editor/text_style_sheet.dart', 'lib/features/editor/note_table_block.dart']) {
    test('$path không còn chuỗi cứng', () => expect(hardcodedStrings(File(path).readAsStringSync()), isEmpty));
  }
  for (final gone in ['lib/features/comments/comments_strings.dart', 'lib/features/attachments/attachments_strings.dart', 'lib/features/privacy/privacy_strings.dart', 'lib/core/widgets/app_lock_strings.dart', 'lib/core/widgets/feature_off_strings.dart', 'lib/core/widgets/series_strings.dart', 'lib/core/widgets/notif_flow_strings.dart', 'lib/core/widgets/connectivity_strings.dart', 'lib/features/workspace_admin/ws_danger_strings.dart', 'lib/core/widgets/ws_admin_strings.dart', 'lib/core/widgets/members_strings.dart', 'lib/core/widgets/sheet_strings.dart', 'lib/core/widgets/share_strings.dart', 'lib/core/widgets/link_share_strings.dart', 'lib/features/plans/plan_strings.dart', 'lib/features/notifications/notifications_strings.dart']) {
    test('lớp chuỗi cũ $gone đã bỏ (chữ nằm trong ARB)', () => expect(File(gone).existsSync(), isFalse));
  }

  // WP-18 lát 3: các lớp chuỗi cũ của Cài đặt đã bỏ hết (chữ nằm trong ARB; thư mục settings đã được quét ở trên).
  for (final gone in ['settings_strings', 'settings_reach_strings', 'edit_sim_strings', 'settings_more_strings', 'settings_more2_strings', 'settings_prefs_strings', 'settings_security_strings']) {
    test('lớp chuỗi cũ settings/$gone.dart đã bỏ', () => expect(File('lib/features/settings/$gone.dart').existsSync(), isFalse));
  }
}
