/// Độ dài tối đa của địa điểm (ký tự).
const maxEventLocation = 200;

/// Kiểm địa điểm sau khi cắt khoảng trắng đầu/cuối: rỗng hợp lệ, tối đa [maxEventLocation] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateEventLocation(String raw) => throw UnimplementedError();

/// Các mã trong [attendees] KHÔNG phải thành viên ([memberIds]); giữ thứ tự, không lặp.
List<String> invalidAttendees(List<String> attendees, Set<String> memberIds) => throw UnimplementedError();

/// Bỏ mã rỗng/khoảng trắng và mã trùng, giữ thứ tự xuất hiện đầu tiên.
List<String> normalizeAttendees(List<String> attendees) => throw UnimplementedError();
