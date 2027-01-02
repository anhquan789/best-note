/// Tên tệp an toàn để ghi vào thư mục tạm: bỏ phần đường dẫn (`/`, `\`), ký tự cấm và điều khiển thành "-", không bắt đầu bằng "."
/// (tệp ẩn, `..`), không kết thúc bằng "."/dấu cách, tối đa [maxLength] ký tự (cắt phần tên, giữ đuôi). Rỗng thì "export".
String safeExportFileName(String raw, {int maxLength = 100}) {
  var name = raw.split(RegExp(r'[/\\]')).last;
  name = name.replaceAll(RegExp(r'[\x00-\x1f\x7f<>:"|?*]'), '-');
  name = name.replaceAll(RegExp(r'^[.\s]+|[.\s]+$'), '');
  if (name.isEmpty) return 'export';
  if (name.length > maxLength) {
    final dot = name.lastIndexOf('.');
    final ext = dot > 0 && name.length - dot <= 10 ? name.substring(dot) : '';
    name = name.substring(0, maxLength - ext.length) + ext;
  }
  return name;
}
