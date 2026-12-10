import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';

/// Chữ LƯU vào dữ liệu (hậu tố bản sao, mô tả mẫu, tên dự phòng): chốt theo ngôn ngữ lúc tạo, lấy từ ARB; đổi ngôn ngữ sau đó không sửa dữ liệu đã lưu.
/// Mặc định của các hàm thuần là [vi] (lấy từ ARB `vi`, không có chuỗi cứng).
class StoredTexts {
  const StoredTexts({required this.copyWord, required this.teamTemplateDescription, required this.smartFolderFallback, required this.fileFallback});

  factory StoredTexts.of(AppLocalizations l) => StoredTexts(copyWord: l.storedCopyWord, teamTemplateDescription: l.storedTeamTemplateDesc, smartFolderFallback: l.storedSmartFolderFallback, fileFallback: l.storedFileFallback);

  static final StoredTexts vi = StoredTexts.of(lookupAppLocalizations(const Locale('vi')));

  /// "bản sao" / "copy" / "コピー": tiêu đề bản sao là "Tên (copy)", "Tên (copy 2)"...
  final String copyWord;
  final String teamTemplateDescription;
  final String smartFolderFallback;
  final String fileFallback;
}
