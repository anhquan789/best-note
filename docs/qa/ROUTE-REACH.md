# Tới từng route chỉ bằng cách bấm (Q389)

Bài kiểm: `app/test/release/reach_by_tapping_test.dart`. Bản phát hành (DB thật trên đĩa, chỉ trên máy), bắt đầu ở `/notes`, **chỉ bấm** (không `router.go` để "tới", chỉ để quay lại duyệt tiếp). Bộ duyệt:

- Lấy mọi thứ bấm được từ cây trợ năng (có hành động chạm, trong màn hình), cuộn dần xuống để gặp phần dưới màn hình, mỗi nút chỉ khác số (ô ngày, mục danh sách) bấm một lần.
- Bấm từng nút từ trang mới dựng; thứ mở ra trình đơn/bảng hoặc bung mục tại chỗ thì bấm tiếp từng mục trong đó (bước hai).
- Ở `/settings`, `/notes/search`, `/calendar/search` duyệt thêm một lượt với một chữ trong ô tìm.
- Không bấm: "Đăng xuất" và nút cuối của luồng xóa tài khoản. Mỗi lần quay lại trang, ngôn ngữ, giao diện, vai được đặt lại như ban đầu.
- Hai chế độ: mặc định (CI) có ngân sách 60 lần bấm cho mỗi tổ hợp, chỉ khẳng định không ngoại lệ; `FULL_CRAWL=1 flutter test test/release/reach_by_tapping_test.dart` duyệt đầy đủ (mỗi tổ hợp tới khoảng 20 phút) và khẳng định: route không tới được mà **không có trong bảng lý do** là lỗi; route **có trong bảng mà nay tới được** thì bảng cũ; không ngoại lệ khi bấm.
- Năm tổ hợp: vi/chủ, vi/người sửa, vi/người chỉ xem, en/chủ, ja/chủ.

## Kết quả (duyệt đầy đủ, 127 route)
| Tổ hợp | Tới được | Lỗi |
|---|---|---|
| vi/chủ | 86 | không |
| vi/người sửa | 84 (thiếu: chuyển quyền chủ, xóa không gian; đúng, chỉ chủ) | không |
| vi/người chỉ xem | 75 (thiếu thêm các nút tạo/sửa; đúng) | không |
| en/chủ, ja/chủ | 86, đúng cùng tập với vi | không |

**Không tìm ra route "mồ côi" nào** (có trong bảng route mà không nút nào dẫn tới, không có lý do): 41 route không tới được đều có lý do trong `explainedUnreachable` (đăng nhập/giới thiệu chỉ hiện khi chưa vào app; liên kết sâu hoặc mã gõ tay; tính năng cần máy chủ bị cổng `Entry.*` ẩn ở bản chỉ trên máy; chỉ bản thử; cần dữ liệu bộ chạy không có). Không ngoại lệ nào khi bấm.

## Trang Cài đặt: không mục nào phải dùng ô tìm
Mỗi nhóm ở trang chính bấm vào là bung ra đủ các mục. Bản đầu của bộ duyệt kết luận nhầm rằng 23 trang (Ngôn ngữ, Thông báo, Trợ giúp...) chỉ tới được bằng ô tìm: trang giữ nguyên nhóm đang mở, nên lần bấm thứ hai đóng nhóm lại và mục con biến mất. Đã sửa bộ duyệt; `app/test/settings/settings_all_items_by_tapping_test.dart` (chạy trong CI) mở từng nhóm, bấm từng mục và kiểm đúng màn, với chủ, người sửa, người chỉ xem. Trong log duyệt đầy đủ, `#q=a` ở cột "từ đâu" chỉ nói đường tìm thấy trước, không có nghĩa là đường duy nhất.

## Nút bấm mà "không có gì xảy ra"
Bộ duyệt ghi 177 nút (vi/chủ) mà bấm xong chữ trên màn không đổi và không có trình đơn mới. Phần lớn không phải lỗi: ô nhập chữ (chỉ lấy tiêu điểm), nút chọn sẵn ("Tất cả", "Hôm nay" khi đang ở hôm nay, chip lọc đã bật), nút chuyển kiểu (đậm, nghiêng, màu, biểu tượng ở màn kiểu ghi chú đổi màu nhưng không đổi chữ). Bài **chưa** phân biệt được "đổi mà không đổi chữ" với "không làm gì", nên không khẳng định về nhóm này; danh sách nằm ở log `DEAD` khi chạy đầy đủ, chưa có nút nào được xác nhận là chết. Đo bằng cây trợ năng có cờ chọn/bật sẽ chính xác hơn (việc tiếp).

## Lưu ý khi chạy
- Bài bấm thật nên tạo ghi chú, sự kiện, đổi cài đặt trong DB tạm; có lần xóa mất thư mục thông minh "Việc cần làm" nên trang của nó hiện "Không tìm thấy" (hệ quả của bài, không phải lỗi).
- Chưa kiểm: màn có điều kiện cần dữ liệu máy chủ (bình luận, phiên bản, lời mời, thành viên thứ hai); đã có Q382/Q386 phủ phần không gian chung bằng luồng riêng.
