# Một lệnh sinh lại các tệp sinh ra (`tool/regen_generated.sh`)

> Nhánh: `test/pr-ci-merge-ref-check` · Ngày: 2026-12-12 · PR: Q108 · Gói: WP-19 (bài học #355) · Không đụng `app/`.

## Vì sao
Bản nháp `docs/release-notes-draft.md` đọc danh sách thư mục `docs/features` từ git, nên sinh nó trước khi README của chính PR được commit làm CI đỏ trên merge-ref (#355); mục lục `docs/features/README.md` (Q97) cũng lệch khi hai PR cùng sinh lại. Quy trình nằm rải rác nên dễ sai thứ tự.

## Thay đổi
- `docs/AGENT-PLAYBOOK.md`: mục mới **"Tệp sinh ra"** liệt kê ba tệp (`docs/features/README.md`, `docs/release-notes-draft.md`, `docs/i18n/review-sheet.md`), lệnh sinh từng tệp và thứ tự đúng: viết README → commit README → `bash tool/regen_generated.sh` → commit tệp sinh ra.
- `tool/regen_generated.sh`: chạy ba công cụ theo thứ tự (mục lục, bản nháp với `--head HEAD`, bảng i18n). **Từ chối chạy** (thoát 1, in danh sách) khi còn README hoặc ảnh chức năng chưa commit, để không lặp lỗi #355.
- `tool/tests/regen_generated_test.py` (nối `run_all.sh`): script tồn tại và chạy được; gọi đủ ba công cụ đúng thứ tự, có `--head HEAD` và chốt chặn README chưa commit; chạy hai lần liên tiếp không đổi tệp nào (bỏ qua và nói rõ nếu cây đang có README chưa commit); playbook có mục "Tệp sinh ra" nêu đủ ba tệp, lệnh và thứ tự.
- Trên repo sạch, `bash tool/regen_generated.sh` **không tạo thay đổi nào** (đã kiểm: `git status` trống sau khi chạy).

## Ảnh chụp
Chỉ công cụ và tài liệu, không có giao diện nên không có ảnh.

## Kiểm thử
- `python3 tool/tests/regen_generated_test.py` (6 test); `bash tool/tests/run_all.sh`.

## Ghi chú / việc còn lại
Nếu sau này có thêm tệp sinh ra có test chống lệch thì thêm vào script, vào mục playbook và vào `GENERATED` trong test.
