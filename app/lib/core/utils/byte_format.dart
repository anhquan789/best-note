import '../../l10n/formats.dart';

/// Đổi số byte sang chuỗi dễ đọc: B, KB, MB, GB (bội 1024), một chữ số thập phân, dấu thập phân theo ngôn ngữ [lang]. Số âm coi như 0.
String formatBytes(int bytes, {String lang = 'vi'}) => bytes <= 0 ? '0 B' : formatByteSize(lang, bytes);
