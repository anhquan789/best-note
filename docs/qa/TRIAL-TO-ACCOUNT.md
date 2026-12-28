# Từ dùng thử sang tài khoản (Q379)

> Nhánh `test/trial-to-account` · 2026-12-28 · Chỉ thêm bài kiểm, không đổi mã app, không chữ mới. Cùng loạt với [`FIRST-WEEK-RELEASE.md`](FIRST-WEEK-RELEASE.md) và [`FIRST-WEEK-BY-TOUCH.md`](FIRST-WEEK-BY-TOUCH.md).

## Bài kiểm
`app/test/release/trial_to_account_test.dart`, chạy cho **vi, en, ja** (khoảng 35 giây mỗi ngôn ngữ). Chế độ phát hành, DB SQLite **trên đĩa** (mỗi máy một thư mục), máy chủ `InMemoryDocStore` dùng chung, cổng đăng nhập `FakeFirebaseAuthGateway`, đồng bộ không hẹn giờ (chỉ chạy khi gọi). Đăng nhập, đồng ý, giới thiệu, chọn không gian, hộp bật đồng bộ và hộp "Đưa dữ liệu trên máy này vào tài khoản?" đều đi bằng **bấm và gõ**.

| Bước | Kiểm |
|---|---|
| 1. Bản dùng thử (chưa Firebase): ghi chú (trong thư mục, gắn thẻ), thư mục, thẻ, việc, sự kiện | Đủ năm loại ở DB `local` |
| 2. Cập nhật lên bản có tài khoản, cùng máy: đăng ký, tạo không gian, **bật đồng bộ**, **Đưa vào tài khoản** | Hộp hỏi hiện; đủ dữ liệu, không nhân đôi |
| 3. Đồng bộ hai lần | Máy chủ có **đúng một bản** mỗi thứ (ghi chú, thư mục, thẻ, sự kiện, việc) |
| 4. Tắt mở lại; đăng xuất; đăng nhập lại | Vẫn đăng nhập sau khi mở lại; đăng xuất về màn chào; đăng nhập lại đủ, không hỏi đưa dữ liệu lần nữa, máy chủ vẫn một bản |
| 5. Đăng ký tài khoản khác trên cùng máy | **Không thấy dữ liệu** tài khoản trước, không được mời đưa dữ liệu dùng thử vào tài khoản mới; máy chủ của tài khoản trước còn nguyên |
| 6. Máy thứ hai, cùng tài khoản | Không hỏi đưa dữ liệu (không có dữ liệu dùng thử); kéo về đủ; đồng bộ lại không nhân đôi |
| 7. Máy thứ ba: **tắt app giữa chừng khi chuyển dữ liệu** (ngắt sau lô thứ hai) | Mở lại vẫn đăng nhập và được hỏi tiếp (lượt dở); xong đủ, không nhân đôi |
| 8. **Tắt app ngay khi bấm đăng xuất** | Mở lại không kẹt (về danh sách hoặc màn chào), dữ liệu còn, đăng nhập lại đủ |

Mỗi bước vẫn kiểm: không ngoại lệ chưa bắt, không chữ "giả lập"/"chưa khả dụng".

## Kết quả
Cả ba ngôn ngữ **xanh**: luồng dữ liệu (chuyển, đồng bộ, đăng xuất, đăng nhập lại, máy thứ hai, tài khoản khác, ngắt giữa chừng) **không có lỗi**, nên không có PR sửa lỗi cho phần này.

Hai lần thử phá, cả hai **không làm bài đỏ**, và vì sao:
- Bỏ sổ ghi (ledger) khi tiếp tục lượt chuyển dở: vẫn không nhân đôi, vì bản ghi được ghi theo mã cố định (ghi đè, không thêm mới). Sổ ghi phục vụ việc hoàn tác, không phải chống trùng.
- Bỏ điều kiện "dữ liệu dùng thử đã thuộc tài khoản khác thì không hỏi": vẫn không hỏi, vì điều kiện số lượng/mốc thời gian không đổi cũng đã chặn. Hai lớp bảo vệ, bài không phân biệt được.

## Điều tìm ra ngoài luồng dữ liệu (xem PR riêng)
Ghi chú của chính người dùng hiện **"Thành viên cũ"** với ảnh "?" trong danh sách ghi chú, ngay cả ở bản dùng thử một người. Lý do: dòng tác giả lấy tên từ bảng thành viên, nhưng bảng này chỉ được thêm chính mình khi màn Thành viên/Hồ sơ được mở. Đã có test đỏ và sửa ở PR riêng.

## Chưa làm
Đăng nhập bằng Google/Apple (chỉ email), tài khoản có nhiều không gian chung, ghi chú khóa, xung đột khi hai máy cùng sửa một ghi chú (đã có `sync_world`), mất mạng giữa lúc đồng bộ.
