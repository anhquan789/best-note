# Bảng duyệt bản dịch (en/ja)

`review-sheet.md` là bảng cho người bản ngữ duyệt bản dịch en/ja (bản dịch hiện là bản nháp, xem WP-18 trong `docs/BACKLOG.md`).

- **Sinh lại** (không cần Flutter, chỉ cần Python 3): `python3 tool/i18n_review_sheet.py` (hoặc `--format csv --out review.csv` để mở bằng bảng tính). CI không chạy script này; sinh lại mỗi khi ARB đổi.
- **Nội dung**: mỗi chuỗi một dòng (khóa, nhóm, ngữ cảnh từ `@khóa.description` nếu có, vi, en, ja, tham số/số nhiều, ghi chú như `thiếu en`, `en giống vi`, `tham số lệch ja`). Nhóm **Văn bản pháp lý** (`authLegal*`, `authDelInfo*`, `privacyLegal`) đứng riêng ở đầu vì cần luật sư hoặc người bản ngữ có chuyên môn rà.
- **Gửi lại**: hướng dẫn ở đầu bảng; chỗ sửa đi qua PR vào `app/lib/l10n/app_en.arb` hoặc `app_ja.arb`.
- **Test của script**: `python3 tool/tests/i18n_review_sheet_test.py` (cũng chạy trong `bash tool/tests/run_all.sh`).
- Mở rộng nhóm pháp lý: thêm mẫu vào `LEGAL_PATTERNS` trong `tool/i18n_review_sheet.py`.
