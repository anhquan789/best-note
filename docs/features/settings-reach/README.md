# Vùng với tới của ngón cái

> Nhánh: `feat/settings-reach` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-SET-REACH` (Hiệu chỉnh vùng với tới của ngón cái). Hàng đợi Q46, lát 6 của WP-15.

## Mục tiêu
Đo tầm với của ngón cái bằng vài cú chạm, hiển thị vùng xanh/vàng/đỏ quanh các điều khiển chính, gợi ý bố cục một tay và lưu tay thuận để nút chính nằm trong tầm tay.

## Cách hoạt động
- Lối vào: Cài đặt → Giao diện và ngôn ngữ → "Vùng với tới của ngón cái" (`/settings/reach`); có lối tắt "Tinh chỉnh trong Studio".
- Bước 1: chọn tay phải/trái. **Đổi tay sẽ đo lại từ đầu** (xóa kết quả đã lưu, chọn lại cùng tay thì giữ). Bước 2: chạm 3–5 điểm xa nhất trên khung điện thoại vẽ đúng tỉ lệ 393×852 dp (toạ độ quy về khung này nên không phụ thuộc kích thước màn hình thật); "Bỏ chạm cuối", "Làm lại", hoặc "Dùng cỡ tay trung bình" (năm điểm mẫu, đối xứng theo tay).
- Tính toán (`app/lib/data/settings/reach.dart`): tầm với = khoảng cách trung bình từ mỏ neo (góc dưới phía tay cầm) tới các điểm chạm, **bị chặn trong 200–700 dp**. Vùng xanh ≤ 0,8 tầm với, vàng ≤ 1,12, còn lại đỏ. Bước 3 hiện tầm với (dp và cm), vùng của thanh công cụ / nút + / thanh điều hướng, và gợi ý (đưa thanh công cụ xuống dưới = chế độ một tay); "Áp dụng tất cả gợi ý" bật chế độ một tay.
- Lưu: "Xong, lưu kết quả" ghi `look_reach` (dp) cùng tay thuận `look_hand` vào cài đặt **Máy này**; chế độ một tay là `look_onehand`. Mọi thứ chỉ ở máy này, không gửi đi, không đồng bộ; dùng được ngoại tuyến. Có trong Nhật ký cài đặt. **Đường thoát về mặc định**: "Dùng mặc định (xóa kết quả đo)" xóa kết quả, chế độ một tay và tay thuận.
- Áp dụng thật: nút + của danh sách Ghi chú nay nằm cùng bên tay cầm đã lưu (mặc định bên phải).
- Chỉ dùng token có sẵn (khoảng cách, bo góc, nét viền, màu `success/warn/danger` và bản soft); toạ độ khung tham chiếu là hằng hình học của bài đo nằm ở tầng dữ liệu.

## Ảnh chụp
![Đo (sáng)](screenshots/measure-light.png)
![Đo (tối)](screenshots/measure-dark.png)
![Kết quả và gợi ý (sáng)](screenshots/result-light.png)
![Kết quả và gợi ý (tối)](screenshots/result-dark.png)

## Kiểm thử
- `app/test/settings_reach/reach_test.dart`: mỏ neo, tối thiểu 3 / tối đa 5 điểm, tầm với trong biên (giá trị ngoài biên bị chặn, 0/âm là chưa đo), ngưỡng vùng 0,8/1,12, cỡ tay trung bình hai tay như nhau, bố cục và gợi ý, lưu/đổi tay/đặt lại, phạm vi Máy này.
- `reach_page_test.dart`: chạm điểm trên khung, giới hạn 5 điểm, bỏ chạm cuối/làm lại, lưu, cỡ tay trung bình, đổi tay đo lại, áp dụng gợi ý, thoát về mặc định, ngoại tuyến và không tràn ở chữ 200% tối.
- `fab_hand_test.dart`: nút + của Ghi chú theo tay thuận.

## Ghi chú / việc còn lại
- Chế độ một tay mới được LƯU; thanh công cụ của các màn chưa tự chuyển xuống dưới (cần áp dụng ở từng màn, lát sau). Nút + của Lịch chưa theo tay thuận.
- Chưa có hoạt ảnh vẽ ngón tay/vòng cung và rung khi chạm như prototype; khung đo chiếm gần hết chiều rộng nên cần cuộn xuống để xem kết quả.
- Đề xuất CS-04/CS-03 đang chờ chủ dự án duyệt ở G1 (GQ-33).
