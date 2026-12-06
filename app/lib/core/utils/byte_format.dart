/// Đổi số byte sang chuỗi dễ đọc: B, KB, MB, GB (bội 1024), một chữ số thập phân, dấu phẩy kiểu Việt. Số âm coi như 0.
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var value = bytes / 1024;
  var i = 0;
  while (value >= 1024 && i < units.length - 1) {
    value /= 1024;
    i++;
  }
  return '${value.toStringAsFixed(1).replaceFirst('.', ',')} ${units[i]}';
}
