/// Đường dẫn tới sự kiện, kèm lần xảy ra (`at` = mili giây UTC của giờ bắt đầu) khi mở từ một lần của sự kiện lặp.
String eventPath(String id, {DateTime? at, bool edit = false}) => throw UnimplementedError();

/// Đọc `at` từ địa chỉ; thiếu hoặc hỏng → null.
DateTime? occurrenceFromQuery(Uri uri) => throw UnimplementedError();
