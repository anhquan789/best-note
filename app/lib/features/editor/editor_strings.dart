import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của trình soạn thảo ở chế độ chỉ đọc (SCR-EDIT-READONLY) và mục lục (SCR-NOTE-OUTLINE) theo ngôn ngữ đang chọn.
class EditorStrings {
  const EditorStrings(this.l);
  final AppLocalizations l;

  String get chipViewer => l.edEdChipViewer;
  String get chipCommenter => l.edEdChipCommenter;
  String get bannerViewer => l.edEdBannerViewer;
  String get bannerCommenter => l.edEdBannerCommenter;
  String get checkBlocked => l.edEdCheckBlocked;
  String get rejectedTitle => l.edEdRejectedTitle;
  String get rejectedText => l.edEdRejectedText;
  String get draftCaption => l.edEdDraftCaption;
  String get copyDraft => l.edEdCopyDraft;
  String get draftCopied => l.edEdDraftCopied;
  String get rejectedDetails => l.edEdRejectedDetails;
  String get outline => l.edEdOutline;
  String get outlineClose => l.edEdOutlineClose;
  String get toTop => l.edEdToTop;
  String get toBottom => l.edEdToBottom;
  String sectionNow(String title) => l.edEdSectionNow(title);
  String words(int n) => l.edEdWords(n);
  String readMinutes(int m) => l.edEdReadMinutes(m);
  String outlineItem(String title) => l.edEdOutlineItem(title);
  String attachmentsChip(int n) => l.edEdAttachmentsChip(n);
  String imagesChip(int n) => l.edEdImagesChip(n);

  /// Lối vào Bình luận (SCR-CMT-LIST) kèm số luồng đang mở.
  /// Nhãn đọc cho dấu bình luận ở đoạn và cho nút bình luận ở tiêu đề.
  String blockComments(int n) => l.edEdBlockComments(n);
  String commentsUnresolved(int n) => n == 0 ? l.edEdCommentsChipEmpty : l.edEdCommentsUnresolved(n);

  String commentsChip(int n) => n == 0 ? l.edEdCommentsChipEmpty : l.edEdCommentsChip(n);
}

extension EditorStringsContext on BuildContext {
  EditorStrings get edEd => EditorStrings(l10n);
}
