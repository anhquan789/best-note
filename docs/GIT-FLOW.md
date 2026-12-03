# Git flow của best-note

## 1. Nhánh và môi trường
| Nhánh | Vai trò | Firebase | Ai được đẩy vào |
|---|---|---|---|
| `main` | **Production** — chỉ chứa thứ đã chạy ổn trên staging | `bestnote-prod` | Chỉ qua PR `staging → main` (release) hoặc `hotfix/*`; **chỉ chủ dự án merge** |
| `staging` | **Dev và thử nghiệm** — nơi gộp mọi chức năng mới | `bestnote-staging` | Chỉ qua PR từ `feat/*`, `fix/*`, `chore/*` |
| `feat/<tên-chức-năng>` | Một chức năng, đặt theo tên chức năng (kebab-case, vd `feat/note-pin`) | emulator | Một agent/dev |
| `fix/<tên>` | Sửa lỗi nhỏ trên staging | emulator | |
| `hotfix/<tên>` | Sửa khẩn lỗi production, cắt từ `main` | emulator | |
| `chore/<tên>` | Tooling, tài liệu, CI | — | |

Môi trường `dev` trong `.firebaserc` chỉ dùng emulator, không có project thật.

## 2. Thứ tự làm việc
```
staging ──o────────────────────o──────o────────▶  (gộp liên tục)
           \                  /        \
            feat/note-pin ───o          └─▶ release PR ─▶ main (tag vX.Y.Z)
```
1. `git fetch origin && git checkout -b feat/<tên> origin/staging`
2. Làm theo `docs/AGENT-PLAYBOOK.md` (test đỏ → code xanh → dọn → tài liệu + ảnh).
3. Mở PR **vào `staging`** (`gh pr create --base staging`). Không bao giờ vào `main` trừ hotfix và release.
4. Reviewer review, CI xanh → merge vào `staging` bằng **merge commit** (không squash, để giữ thứ tự commit test-trước-code của `tdd_guard`).
5. Khi một lô chức năng trên `staging` đã chạy ổn (CI xanh, đã deploy `bestnote-staging` và thử tay): mở PR `staging → main`, chủ dự án duyệt và merge bằng merge commit, rồi gắn tag `vX.Y.Z`.
6. **Hotfix:** `hotfix/<tên>` cắt từ `main` → PR vào `main` → sau khi merge, merge `main` ngược vào `staging` (PR `chore/sync-main`).
7. Xóa nhánh sau khi merge.

## 3. Quy tắc cứng
- Không push trực tiếp vào `main` và `staging`.
- Không xếp chồng PR: một nhánh chức năng cắt từ `staging` mới nhất, không cắt từ nhánh chức năng khác.
- Agent **không bao giờ merge vào `main`**. Reviewer chỉ được merge PR vào `staging`; PR vào `main` luôn do chủ dự án merge.
- PR còn xung đột với `staging` thì tác giả merge `origin/staging` vào nhánh mình (không rebase nhánh đã push), chạy lại test, rồi push.
- Mỗi PR một mục đích; mô tả theo `.github/PULL_REQUEST_TEMPLATE.md`.

## 4. CI theo nhánh
- Mọi PR vào `main`/`staging` chạy: `tdd-guard`, `feature-docs`, `app`, `functions`, `rules`.
- PR release (`staging → main`) bỏ qua `tdd-guard` và độ phủ mã mới vì từng chức năng đã qua cổng này ở PR của nó.
- Deploy tự động theo nhánh (staging → `bestnote-staging`, main → `bestnote-prod`) sẽ thêm khi cài Firebase thật.

## 5. Tài liệu và ảnh chụp cho mỗi chức năng
Nhánh `feat/<slug>` sửa `app/lib/**` **bắt buộc** có:
- `docs/features/<slug>/README.md` (mẫu `docs/features/_TEMPLATE.md`).
- Ít nhất một ảnh trong `docs/features/<slug>/screenshots/` (png/jpg/webp, mỗi ảnh ≤ 800 KB; nên có bản sáng và tối). Chụp từ simulator iPhone 17 Pro hoặc golden test.

CI job `feature-docs` (`tool/feature_docs_guard.sh`) kiểm điều này; thiếu thì PR đỏ. Nhánh `fix/`, `hotfix/`, `chore/`, `task/` cũ và PR release được miễn.

## 6. Quy trình test trước, code sau (giữ nguyên)
1. Commit `test: <việc> (red)` chỉ chứa test (được kèm khung khai báo tối thiểu để biên dịch).
2. Commit `feat: ...` làm test xanh. 3. Commit `refactor: ...` nếu cần.
4. Không xóa/nới test sau bước đỏ; nếu test sai thật, commit riêng `test(fix): ...` và nêu lý do trong PR.
5. Trước khi mở PR: `flutter analyze`, `flutter test`, hai lệnh grep của skill `theme-consistency`.

## 7. Chuyển đổi từ flow cũ (một nhánh `main`)
- Nhánh `task/*` đã mở vẫn được hoàn tất; PR của chúng phải đổi base sang `staging` (`gh pr edit <số> --base staging`).
- Nhánh mới đặt tên `feat/<tên>`. Tiền tố `task/` không dùng nữa.
