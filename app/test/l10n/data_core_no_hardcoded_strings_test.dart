import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'features_no_hardcoded_strings_test.dart' show hardcodedStrings;

/// Q61 (kết): tầng `lib/data/**` và `lib/core/**` không còn chuỗi có dấu/chữ Nhật cứng, trừ các tệp dưới đây (mỗi mục kèm lý do).
/// Bỏ `data/fake/` (dữ liệu mẫu) và tệp sinh mã.
const _allowed = <String, String>{
  'core/env/app_env.dart': 'thông báo ArgumentError cho lập trình viên (cấu hình build), không hiện cho người dùng',
  'core/utils/calendar_labels.dart': 'bảng nhãn ngày giờ đã chọn theo Locale (vi/en/ja); chuyển sang intl DateFormat ở Q64',
  'core/utils/quick_parse.dart': 'từ khóa nhận diện câu nhập nhanh (vi/en/ja) trong biểu thức chính quy; đa ngôn ngữ hóa ở Q62',
  'core/utils/rrule.dart': 'FormatException cho lập trình viên khi chuỗi RRULE sai, không hiện cho người dùng',
  'core/utils/text_fold.dart': 'bảng chữ có dấu để bỏ dấu khi so khớp, không phải chữ giao diện',
  'data/calendar/event_time.dart': 'chú thích assert/ném lỗi cho lập trình viên về giờ sự kiện',
  'data/db/app_database.dart': 'StateError cho lập trình viên khi nâng cấp cơ sở dữ liệu',
  'data/db/calendar_window.dart': 'ArgumentError cho lập trình viên',
  'data/drift/drift_note_actions_repository.dart': 'hậu tố "(bản sao)" LƯU vào tiêu đề ghi chú, chốt theo ngôn ngữ lúc tạo (chưa theo ngôn ngữ; Q62/Q64 hoặc lát sau)',
  'data/drift/drift_notes_repository.dart': 'tên dự phòng của tác giả đã rời; cần NoteUser có kiểu, để lát sau',
  'data/drift/drift_templates_repository.dart': 'mô tả mẫu LƯU vào dữ liệu, chốt theo ngôn ngữ lúc tạo',
  'data/export/ics.dart': 'FormatException cho lập trình viên khi đọc tệp .ics',
  'data/export/json_export.dart': 'lỗi định dạng tệp xuất cho lập trình viên; chưa có màn nhập hiển thị chúng',
  'data/export/markdown.dart': 'nhãn "thẻ:" nằm trong NỘI DUNG tệp xuất, phải đọc lại được (định dạng tệp cố định)',
  'data/export/note_export.dart': 'nội dung tệp xuất ghi chú, định dạng cố định',
  'data/export/workspace_archive.dart': 'nội dung tệp README trong gói xuất, ngôn ngữ cố định',
  'data/export/zip_store.dart': 'FormatException cho lập trình viên khi đọc zip',
  'data/meeting/meeting_agenda.dart': 'tiêu đề khối LƯU trong ghi chú họp và bộ nhận diện thời lượng; đa ngôn ngữ hóa ở Q62',
  'data/meeting/meeting_capture.dart': 'tiêu đề khối LƯU trong ghi chú họp; đa ngôn ngữ hóa ở Q62',
  'data/meeting/meeting_notes.dart': 'tiêu đề khối LƯU trong ghi chú họp; đa ngôn ngữ hóa ở Q62',
  'data/meeting/text_to_event.dart': 'từ khóa phân tích câu thành sự kiện (vi/ja); đa ngôn ngữ hóa ở Q62',
  'data/models/calendar_event.dart': 'thông báo assert cho lập trình viên',
  'data/models/invite.dart': 'dữ liệu mẫu của lời mời giả',
  'data/models/share_link.dart': 'ArgumentError cho lập trình viên',
  'data/notes/attachment_policy.dart': 'tên tệp dự phòng LƯU vào dữ liệu khi tên rỗng',
  'data/notes/note_actions.dart': 'hậu tố "(bản sao)" LƯU vào tiêu đề và bộ nhận diện hậu tố',
  'data/notes/note_views.dart': 'tên thư mục thông minh dự phòng LƯU vào dữ liệu; giao diện đổi qua smartFolderName',
  'data/privacy/crash_report.dart': 'dấu "[ẩn]" trong báo cáo lỗi gửi đi, không hiện cho người dùng',
  'data/providers/auth_providers.dart': 'UnimplementedError cho lập trình viên (bản release chưa nối)',
  'data/providers/export_providers.dart': 'tên không gian dự phòng trong tên tệp xuất',
  'data/providers/meeting_providers.dart': 'so khớp tiêu đề khối "Ghi chú" đã LƯU trong ghi chú họp',
  'data/providers/note_views_providers.dart': 'tên thư mục thông minh gợi ý LƯU dữ liệu; giao diện đổi qua smartFolderName',
  'data/providers/share_providers.dart': 'UnimplementedError cho lập trình viên (bản release chưa nối)',
  'data/settings/setting_scopes.dart': 'thông báo ArgumentError cho lập trình viên (không hiện cho người dùng)',
  'data/share/share_links.dart': 'ArgumentError cho lập trình viên',
  'data/sync/unconfigured_gateway.dart': 'RemoteUnavailable cho cổng chưa cấu hình; chưa hiện cho người dùng, ErrCode khi nối máy chủ thật (M1)',
};

bool _skip(String p) => p.contains('/fake/') || p.endsWith('.g.dart');

void main() {
  final files = [
    for (final dir in ['lib/data', 'lib/core']) for (final f in Directory(dir).listSync(recursive: true)) if (f is File && f.path.endsWith('.dart') && !_skip(f.path)) f,
  ];

  test('có tệp để kiểm', () => expect(files.length, greaterThan(100)));

  for (final f in files) {
    final name = f.path.substring('lib/'.length);
    if (_allowed.containsKey(name)) continue;
    test('$name không còn chuỗi cứng', () => expect(hardcodedStrings(f.readAsStringSync()), isEmpty));
  }

  for (final e in _allowed.entries) {
    test('ngoại lệ ${e.key} còn cần thiết và có lý do', () {
      expect(e.value.length, greaterThan(15), reason: 'ghi lý do cụ thể');
      expect(hardcodedStrings(File('lib/${e.key}').readAsStringSync()), isNotEmpty, reason: 'không còn chuỗi cứng thì bỏ khỏi danh sách ngoại lệ');
    });
  }
}
