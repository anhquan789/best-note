# Nâng Blaze và triển khai Cloud Functions (hướng dẫn cho chủ dự án)

> Dành cho người không rành kỹ thuật. **Chỉ chủ dự án làm các bước này**; agent không nâng gói, không deploy, không đổi cấu hình Console. Project: **`teamnotes-dev`** (Firestore `asia-east1`, Cloud Functions cũng ở `asia-east1`). Bối cảnh: `docs/R3-DESIGN.md`, `docs/SYNC-DESIGN.md` mục 7.
> Gói Blaze **bắt buộc gắn thẻ thanh toán**. Hạn mức miễn phí của Spark vẫn còn trên Blaze, và vượt hạn mức mới tính tiền. Vì vậy **bước 1 là đặt cảnh báo ngân sách, trước khi làm bất cứ việc nào khác**.

## Việc KHÔNG làm (giữ nguyên trong đợt này)
- **KHÔNG** bật tính năng trả phí nào khác (Cloud Storage bucket mới, Phone Auth/SMS, Identity Platform nâng cao, BigQuery, Cloud SQL...).
- **KHÔNG** tạo project Firebase/Google Cloud mới (prod chưa có và để sau).
- **KHÔNG** đổi vùng Firestore (không đổi được); **KHÔNG** deploy Rules khi chưa đọc PR kèm theo.
- **KHÔNG** dán khóa dịch vụ, mật khẩu hay mã thanh toán vào kho mã hay issue.

## Bước 0. Chuẩn bị máy (một lần)
```bash
node --version        # cần 22 trở lên
npm install -g firebase-tools
firebase login        # đăng nhập bằng tài khoản có quyền Owner trên teamnotes-dev
cd functions && npm ci && npm run build && npm test && cd ..
```
Dòng cuối phải không báo lỗi (build và test Functions xanh).

## Bước 1. ĐẶT CẢNH BÁO NGÂN SÁCH (làm TRƯỚC khi nâng gói và trước khi deploy)
1. Mở Google Cloud Console → **Billing** → chọn tài khoản thanh toán → **Budgets & alerts** → **Create budget**.
2. Phạm vi: chỉ project `teamnotes-dev`. Số tiền: gợi ý **5 USD/tháng** lúc đầu (chủ dự án chọn).
3. Ngưỡng cảnh báo: 50%, 90%, 100% (gửi email cho chủ dự án).
4. Đây là **cảnh báo, không tự chặn chi tiêu**: nếu muốn chặn cứng phải làm riêng (không khuyến nghị lúc này).
Cách kiểm đã đặt đúng: trang Budgets & alerts liệt kê ngân sách của `teamnotes-dev` với đủ ba ngưỡng.

## Bước 2. Nâng lên Blaze
1. Firebase Console → dự án `teamnotes-dev` → biểu tượng bánh răng → **Usage and billing** → **Modify plan** → chọn **Blaze** → gắn tài khoản thanh toán.
2. Kiểm: trang Usage and billing ghi **Blaze**; ngân sách ở bước 1 xuất hiện cho project.

## Bước 3. Bật API cần cho Functions
Lệnh deploy ở bước 4 tự hỏi và bật các API: Cloud Functions, Cloud Build, Artifact Registry, Cloud Run. Trả lời `Y` khi được hỏi. (Nếu muốn bật trước: Console → APIs & Services → Library, tìm đúng bốn tên trên.) Không bật API khác.

## Bước 4. Deploy Functions
```bash
cd "<thư mục gốc repo đã clone>"   # nơi có firebase.json, KHÔNG phải thư mục firebase/
firebase deploy --only functions --project teamnotes-dev
```
Kết thúc có `Deploy complete!`. Lần đầu có thể mất vài phút. Nếu báo thiếu quyền hoặc thiếu API, đọc thông báo, bật đúng API được nêu rồi chạy lại.

## Bước 5. Kiểm `createWorkspace` đã chạy
1. Lệnh liệt kê: `firebase functions:list --project teamnotes-dev` → thấy `createWorkspace` ở vùng `asia-east1`.
2. Firebase Console → **Functions**: hàm có trạng thái xanh, vùng `asia-east1`.
3. Gọi thử: app **chưa** gọi hàm này (làm ở lát R3); nên bước này chỉ kiểm hàm tồn tại và không lỗi khởi động. Xem nhật ký (bước 6) không có dòng đỏ sau khi deploy.

## Bước 6. Xem nhật ký (log) và chi phí
- **Nhật ký**: `firebase functions:log --project teamnotes-dev`, hoặc Console → Functions → thẻ **Logs**. Tìm dòng mức `ERROR`. Nhật ký không chứa mật khẩu; **đừng** dán nguyên nhật ký lên issue công khai nếu có mã tài khoản, hãy che đi.
- **Chi phí**: Google Cloud Console → Billing → **Reports** (lọc project `teamnotes-dev`), hoặc Firebase Console → Usage and billing. Xem hằng tuần trong tháng đầu. Mốc cần để ý: chi phí > 0 USD kéo dài, hoặc email cảnh báo ngân sách.
- Số liệu dùng Firestore: Firebase Console → Firestore → thẻ **Usage** (đọc/ghi hằng ngày so với hạn mức miễn phí).

## Bước 7. Muốn quay về (hạ gói / gỡ hàm)
1. Gỡ hàm: `firebase functions:delete createWorkspace --region asia-east1 --project teamnotes-dev` (dữ liệu Firestore không bị ảnh hưởng).
2. Hạ về Spark: Firebase Console → Usage and billing → **Modify plan** → **Spark**. Sau khi hạ, Functions ngừng hoạt động; dữ liệu và đồng bộ không gian cá nhân (R2, không cần Functions) vẫn chạy bình thường.
3. Xóa ngân sách ở Cloud Billing nếu không cần nữa.

## Khi gặp sự cố
| Dấu hiệu | Cách xử |
|---|---|
| `Error: HTTP Error: 403 ... billing` khi deploy | Chưa lên Blaze hoặc thẻ bị từ chối: làm lại bước 2 |
| `... requires API ... to be enabled` | Bật đúng API được nêu (bước 3), chạy lại |
| Email cảnh báo ngân sách | Mở Billing → Reports xem dịch vụ nào tốn; nếu không rõ, gỡ hàm (bước 7.1) rồi báo qua issue (không kèm thông tin thanh toán) |
| Deploy báo vùng khác `asia-east1` | Mã đã đổi vùng; kiểm đã cập nhật bản mới nhất (`git pull`) |
