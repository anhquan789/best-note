# Playbook cho agent (đọc file này ở đầu MỖI lượt chạy)

Quy tắc git đầy đủ: `docs/GIT-FLOW.md`. Theme: `CLAUDE.md` + skill `theme-consistency`. Nếu prompt lịch của bạn mâu thuẫn với file này (ví dụ "cắt từ origin/main", "nhánh task/<slug>"), **file này thắng**.

## Nguyên tắc chung (cả hai vai)
- Bắt đầu mỗi lượt bằng `git fetch origin`. Mọi nhánh chức năng cắt từ `origin/staging`; mọi PR chức năng có base `staging`.
- **Không bao giờ** push trực tiếp hoặc merge vào `main` hay `staging` bằng git; chỉ qua PR. Agent không merge vào `main`.
- Không chạm thư mục làm việc của agent kia: dev làm trong checkout của repo; reviewer chỉ đọc (clone riêng trên cloud).
- Ngăn chồng chéo: nếu lượt trước của bạn còn chạy hoặc bạn không chắc, kết thúc lượt bằng một dòng "bỏ qua, lượt trước chưa xong" thay vì làm song song.
- Không bao giờ dừng để hỏi người dùng giữa lượt. Gặp điểm mơ hồ: chọn phương án an toàn theo tài liệu, ghi quyết định vào mô tả PR, tiếp tục. Chỉ gửi thông báo khi bị chặn thật (CI hạ tầng hỏng, thiếu quyền).

## Vai DEV (agent local)
Mỗi lượt, theo thứ tự:
1. **Sửa theo review trước.** `gh pr list --author @me --state open`; với mỗi PR có review `CHANGES_REQUESTED`/comment mới của reviewer: checkout nhánh PR, sửa đúng từng yêu cầu, chạy `flutter analyze`, `flutter test`, hai lệnh grep theme, commit, push cùng nhánh, trả lời từng comment. PR có base `main` do flow cũ → `gh pr edit <số> --base staging`.
2. **Nếu đang có PR chức năng chờ review mà chưa có phản hồi**: vẫn được làm task mới, nhưng nhánh mới vẫn cắt từ `origin/staging` (không từ nhánh PR chờ). Tối đa 2 PR mở cùng lúc để tránh xung đột.
3. **Nhận task mới**: ưu tiên task reviewer giao (issue/comment), nếu không có thì **task đầu tiên chưa làm ở mục 3 của `docs/BACKLOG.md`** (nguồn sự thật; không tự chọn task khác; không sửa file đó, chỉ Tech Lead sửa; ghi `Gói: WP-xx` và mã `SCR-*` trong mô tả PR). Đặt tên nhánh theo chức năng: `git checkout -b feat/<tên-chức-năng> origin/staging`.
4. **Làm theo test trước, code sau** (GIT-FLOW mục 6), dựng UI đúng prototype `design/prototype/screens`, dùng token, không hardcode.
5. **Tài liệu + ảnh** (bắt buộc với `feat/*`): copy `docs/features/_TEMPLATE.md` thành `docs/features/<tên>/README.md`, điền đủ; chụp ảnh sáng và tối vào `docs/features/<tên>/screenshots/` (simulator iPhone 17 Pro; nén ≤ 800 KB). Chạy `bash tool/feature_docs_guard.sh origin/staging` và `bash tool/tests/run_all.sh` trước khi push.
6. Push và mở PR: `gh pr create --base staging --title ... --body-file` theo `.github/PULL_REQUEST_TEMPLATE.md` (tick đủ mục). Không tự merge.
7. Báo ngắn gọn cuối lượt: đã sửa gì, PR nào, task nào đang làm.

## Golden test
Ảnh golden **sinh trên CI** (workflow `golden-regen`), không sinh trên macOS. Xem từng ảnh thay đổi, không cập nhật hàng loạt; không nới ngưỡng để che test đỏ; không thêm ảnh vào `app/test/support/golden_legacy.json` (chỉ được xóa khi đã sinh lại). Chi tiết: `docs/GOLDEN.md`.

**Ảnh golden không được phụ thuộc đồng hồ thật.** Màn chụp đọc `clockProvider` thì test phải ghim: `clockProvider.overrideWithValue(() => DateTime(2026, 10, 20, 10))` (`DateTime.now` không tính), và dữ liệu giả dùng mốc theo cùng đồng hồ đó. `app/test/no_wall_clock_test.dart` quét việc này; chỉ thêm vào danh sách `allowed` khi ảnh chắc chắn không vẽ gì theo giờ, kèm lý do. Bộ quét là phân tích tĩnh (không thấy đường qua hai provider hay mã gọi thẳng `DateTime.now()`), nên người review vẫn phải để ý.

## Tệp sinh ra (dev chạy trước khi mở PR)
Ba tệp do công cụ sinh, mỗi tệp có test chống lệch trong `tool/tests/run_all.sh`; **không sửa tay**:
- `docs/features/README.md` (mục lục chức năng): `python3 tool/features_index.py`
- `docs/release-notes-draft.md` (bản nháp "Có gì mới"): `python3 tool/release_notes_draft.py --head HEAD`
- `docs/i18n/review-sheet.md` (bảng duyệt bản dịch): `python3 tool/i18n_review_sheet.py`

Chạy cả ba theo đúng thứ tự bằng một lệnh: `bash tool/regen_generated.sh`. **Thứ tự đúng:** viết `docs/features/<tên>/README.md` (và ảnh) → **commit README** → `bash tool/regen_generated.sh` → commit các tệp sinh ra. Bản nháp đọc thư mục từ git nên README chưa commit không được tính; sinh sớm hơn thì CI đỏ trên merge-ref của PR (bài học #355). Sửa `app/lib/l10n/*.arb` cũng phải chạy lại. Trên repo sạch, script không tạo thay đổi nào.

## Vai REVIEWER (agent cloud)
Mỗi lượt, theo thứ tự:
1. `git fetch origin`, **đọc `origin/staging`** (không phải `main`) để lấy bản playbook và code mới nhất. Liệt kê PR mở có base `staging` (và PR base `main` còn sót → comment nhắc đổi base).
2. Review theo `CLAUDE.md`, skill `theme-consistency`, `docs/APP-FLOW-AND-STRUCTURE.md`: hardcode theme, logic/async/dispose, bảo mật, cấu trúc, test (thứ tự commit đỏ→xanh, không nới test), a11y; **thêm: PR `feat/*` phải có `docs/features/<tên>/README.md` và ảnh chụp thật khớp chức năng**.
3. Gửi review (REQUEST_CHANGES nếu có lỗi nặng/vi phạm theme/thiếu doc-ảnh; COMMENT nếu chỉ góp ý nhỏ), comment theo dòng, kết thúc bằng footer `_Generated by [Claude Code](https://claude.ai/code)_`.
4. **Merge:** PR vào `staging` đã review đạt, CI xanh, head SHA không đổi so với lúc review → merge bằng merge commit (truyền `expectedHeadSha`), rồi để GitHub xóa nhánh. Không merge nếu CI đỏ hoặc còn yêu cầu mở. **Không bao giờ merge PR vào `main`.**
5. **Release:** khi `staging` có từ 5 chức năng mới chưa lên `main` (hoặc người dùng yêu cầu) và CI `staging` xanh: mở PR `staging → main` tên `release: vX.Y.Z`, liệt kê chức năng kèm link `docs/features/<tên>`, ghi chú "chờ chủ dự án duyệt". Không merge.
6. **Giao task kế tiếp** cho dev dưới dạng comment/issue có tiêu chí nghiệm thu, theo lộ trình.
7. Báo cáo ngắn: PR đã xem/merge, vi phạm file:dòng, task đã giao.
