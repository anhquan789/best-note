import '../../data/settings/reach.dart';

/// Chuỗi của SCR-SET-REACH. TODO(i18n): chuyển sang ARB cùng lát i18n của nhóm Cài đặt.
class ReachStrings {
  static const title = 'Vùng với tới của ngón cái';
  static const proposal = 'Đề xuất CS-04 · CS-03 — chờ chủ dự án duyệt ở G1 (GQ-33)';
  static const handHead = '1 · Bạn cầm máy bằng tay nào?';
  static const handLead = 'Cầm máy như lúc bạn dùng bình thường, chỉ dùng ngón cái. Đổi tay sẽ đo lại từ đầu.';
  static const right = 'Tay phải';
  static const left = 'Tay trái';
  static const tapHead = '2 · Chạm các điểm xa nhất';
  static const canvasLabel = 'Khung điện thoại vẽ đúng tỉ lệ để chạm các điểm xa nhất';
  static const undo = 'Bỏ chạm cuối';
  static const redo = 'Làm lại';
  static const save = 'Xong, lưu kết quả';
  static const sample = 'Không muốn đo? Dùng cỡ tay trung bình';
  static const privacy = 'Kết quả đo chỉ lưu trên máy này, không gửi đi và không đồng bộ sang máy khác.';
  static String count(int n) => '$n/$maxTaps';
  static const hintTitle = 'Chạm ít nhất 3 điểm để xem gợi ý';
  static const hintText = 'Chạm ở các hướng khác nhau: sát mép, giữa, và xa lên trên.';
  static const resultHead = '3 · Kết quả và gợi ý';
  static String reach(int dp) => 'Tầm với của bạn: khoảng $dp dp (≈ ${(dp * 0.016).toStringAsFixed(1).replaceAll('.', ',')} cm)';
  static const saved = 'Đã lưu kết quả đo cho máy này.';
  static const savedHint = 'Đang dùng kết quả đã lưu. Chạm lại để đo mới.';
  static const zoneHead = 'Điều khiển chính của app';
  static const toolbar = 'Thanh công cụ';
  static const fab = 'Nút +';
  static const nav = 'Thanh điều hướng';
  static String zone(ReachZone z) => switch (z) { ReachZone.green => 'xanh (dễ)', ReachZone.yellow => 'vàng (hơi vươn)', ReachZone.red => 'đỏ (khó)' };
  static const suggestHead = 'Gợi ý cho bàn tay bạn';
  static const suggestOneHand = 'Đưa thanh công cụ xuống dưới (chế độ một tay)';
  static const noSuggest = 'Mọi điều khiển chính đã trong tầm với, không cần đổi gì.';
  static const applyAll = 'Áp dụng tất cả gợi ý';
  static const studio = 'Tinh chỉnh trong Studio';
  static const reset = 'Dùng mặc định (xóa kết quả đo)';
  static const resetDone = 'Đã xóa kết quả đo.';
}
