/// Che phần bí mật trong đường dẫn trước khi ghi nhật ký: `/join/<mã mời>` chỉ còn `/join/…`.
String redactRoute(String location) => location.startsWith('/join/') ? '/join/…' : location;
