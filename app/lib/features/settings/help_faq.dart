import '../../l10n/app_localizations.dart';

/// Một câu hỏi thường gặp trong màn Trợ giúp.
class FaqItem {
  const FaqItem(this.question, this.answer);
  final String question, answer;
}

/// Chỉ nêu tính năng chạy được ở bản release hiện tại (chưa có sinh trắc học, đồng bộ máy chủ, liên kết mời);
/// thêm câu mới khi tính năng đó nối xong. Nội dung nháp, chủ dự án chỉnh khi có trang hỗ trợ thật. Chữ nằm trong ARB (`faqNQ`/`faqNA`).
List<FaqItem> helpFaqFor(AppLocalizations l) => [
      FaqItem(l.faq1Q, l.faq1A),
      FaqItem(l.faq2Q, l.faq2A),
      FaqItem(l.faq3Q, l.faq3A),
      FaqItem(l.faq4Q, l.faq4A),
      FaqItem(l.faq5Q, l.faq5A),
    ];
