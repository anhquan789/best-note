import '../core/utils/attachment_rules.dart';
import 'app_localizations.dart';

/// Chuỗi của nhóm Bình luận, Tệp đính kèm và Ảnh cần chọn/ghép theo giá trị. Văn bản nằm trong ARB.
extension CollabL10n on AppLocalizations {
  /// "Chưa có trả lời" hoặc "3 trả lời".
  String commentsRepliesText(int n) => n == 0 ? commentsRepliesNone : commentsReplies(n);

  /// "Chưa có tệp" hoặc "2 tệp · 1,5 MB".
  String attachmentCountText(int n, String size) => n == 0 ? attachmentCountNone : attachmentCount(n, size);

  /// Lý do tệp bị từ chối, kèm tên tệp.
  String attachmentProblemText(AttachmentProblem p, String name) => switch (p) {
        AttachmentProblem.tooLarge => attachmentProblemTooLarge(name),
        AttachmentProblem.typeNotAllowed => attachmentProblemTypeNotAllowed(name),
        AttachmentProblem.empty => attachmentProblemEmpty(name),
        AttachmentProblem.badName => attachmentProblemBadName,
      };
}

/// Bộ đếm ký tự "12/2000" (không phụ thuộc ngôn ngữ).
String commentsCounter(int n, int max) => '$n/$max';

/// Vị trí ảnh "3/10" (không phụ thuộc ngôn ngữ).
String imagePosition(int i, int n) => '$i/$n';

/// Mức phóng "150%" (không phụ thuộc ngôn ngữ).
String imageZoom(double z) => '${(z * 100).round()}%';
