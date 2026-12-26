import '../../l10n/formats.dart';
import '../../data/notes/note_views.dart';
import '../../l10n/app_localizations.dart';

/// Chuỗi của nhóm Ghi chú cần chọn theo giá trị (ghim/bỏ ghim, tên màu, tên biểu tượng, kiểu sắp xếp, điều kiện thư mục thông minh).
/// Văn bản nằm trong ARB; ở đây chỉ chọn khóa.
extension NotesL10n on AppLocalizations {
  String pinLabel(bool on, String title) => on ? pinnedUnpinLabel(title) : pinnedPinLabel(title);

  String styleColorName(int i) => switch (i % 8) {
        0 => noteStyleColor0,
        1 => noteStyleColor1,
        2 => noteStyleColor2,
        3 => noteStyleColor3,
        4 => noteStyleColor4,
        5 => noteStyleColor5,
        6 => noteStyleColor6,
        _ => noteStyleColor7,
      };
  String styleColorLabel(int i) => noteStyleColorLabel(styleColorName(i));

  /// Tên biểu tượng theo mã; mã lạ thì hiện nguyên mã.
  String styleIconName(String name) => switch (name) {
        'note' => noteStyleIconNote,
        'star' => noteStyleIconStar,
        'folder' => noteStyleIconFolder,
        'tag' => noteStyleIconTag,
        'sparkle' => noteStyleIconSparkle,
        'calendar' => noteStyleIconCalendar,
        'checklist' => noteStyleIconChecklist,
        'flag' => noteStyleIconFlag,
        'map_pin' => noteStyleIconMapPin,
        'mail' => noteStyleIconMail,
        'image' => noteStyleIconImage,
        'globe' => noteStyleIconGlobe,
        _ => name,
      };
  String styleIconLabel(String name) => noteStyleIconLabel(styleIconName(name));

  String gallerySortName(GallerySort s) => s == GallerySort.edited ? noteViewsSortEdited : noteViewsSortName;
  String gallerySortedBy(GallerySort s) => noteViewsSortedBy(gallerySortName(s));
  String galleryGroupName(GalleryGroupKey k) => switch (k) {
        GalleryGroupKey.today => noteViewsGroupToday,
        GalleryGroupKey.week => noteViewsGroupWeek,
        GalleryGroupKey.older => noteViewsGroupOlder,
        GalleryGroupKey.all => noteViewsGroupAll,
      };

  String smartRuleLabel(SmartRule r, {String tagName = ''}) => switch (r) {
        TagRule() => tagName.isEmpty ? noteViewsRuleTag : '#$tagName',
        PinnedRule() => noteViewsRulePinned,
        ChecklistRule() => noteViewsRuleChecklist,
        EditedWithinRule(:final days) => noteViewsRuleEditedWithin(days),
        EditedBetweenRule(:final fromDay, :final toDay) => noteViewsRuleEditedBetween(formatMonthDay(localeName, fromDay), formatMonthDay(localeName, toDay)),
      };
}
