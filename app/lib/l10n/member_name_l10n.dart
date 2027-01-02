import 'app_localizations.dart';

/// Câu có tên thành viên: chưa đặt tên thì thay bằng "thành viên này" (không bao giờ thay bằng email), viết hoa nếu đứng đầu câu.
extension MemberNameL10n on AppLocalizations {
  String withMember(String name, String Function(String name) sentence) {
    if (name.trim().isNotEmpty) return sentence(name);
    final s = sentence(memberUnnamed);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }
}
