# Prototype giao diện HTML/CSS/JS (T205p/q/r/s)

> **TRẠNG THÁI: NHÁP THAM CHIẾU — KHÔNG PHẢI ĐẶC TẢ.** Đặc tả chính thức: `docs/ux/SCREENS.md` (mã SCR-…), `docs/ux/screens/*.md`, `docs/ux/FLOWS.md`, stories, PERMISSIONS, NFR. **Khi prototype mâu thuẫn với tài liệu thì tài liệu thắng.** Mã màn hình của prototype (`SCR-AUTH-…`, `SCR-CAL-MONTH`…) là mã cũ chỉ để tra cứu; bảng ánh xạ sang mã chính thức ở [`MAPPING.md`](MAPPING.md). Prototype chứa giả định chưa duyệt (xem `UX-FINDINGS.md`) và cả tính năng ngoài 1.0 theo D-73 (họp trực tiếp/bảng vẽ, cài đặt mở rộng). Dùng để: xem hành vi và thử thao tác trên nhiều cỡ máy, làm đầu vào cho T205f (prototype Flutter), T206, T207. **Logic phân quyền trong prototype chỉ minh họa; nguồn quy tắc là PERMISSIONS.md, thực thi ở Security Rules.**

Bộ màn hình bấm được của toàn bộ app Team Calendar Notes, để **thử thao tác có khó không** trên nhiều cỡ máy trước khi viết Flutter. Thiết kế tham chiếu, đóng băng từ Gate G2 (D-145): chỉ làm tham chiếu hình ảnh theo PROTOTYPE-FIDELITY (PF-1); đặc tả chính thức vẫn thắng về chức năng.

## Chạy
```bash
cd design/prototype
python3 -m http.server 8765      # rồi mở http://localhost:8765/
```
(Hoặc trong Claude Code: cấu hình `prototype` ở `.claude/launch.json`.) Cần web server tĩnh vì các màn hình lồng nhau bằng iframe.

## Có gì
| Đường dẫn | Nội dung |
|---|---|
| `meeting-stage.html` | **Sân khấu họp**: nhiều thiết bị (iPad vẽ, điện thoại gõ, người xem…) cùng MỘT cuộc họp thật, đồng bộ qua `assets/js/live.js`; bot đồng đội, nhật ký sự kiện |
| `index.html` | Kho màn hình: ảnh xem trước sống, lọc theo khu/mức, tìm theo ID/story, độ phủ 145 story, luồng, bài thử |
| `lab.html` | Phòng thử: 11 thiết bị (280→1280 dp) + xoay + so sánh nhiều máy; vi/en/ja, sáng/tối, chữ 85–200%, vai trò, ngoại tuyến, trạng thái màn hình; kiểm vùng chạm < 44px, vùng với tới ngón cái, bài thử đếm chạm/thời gian |
| `screens/<khu>/*.html` | Mỗi file một màn hình; thư mục theo khu (01-onboarding-auth … 12-settings-more) |
| `assets/` | `css/` token + thành phần dùng chung, `js/core.js` (điều hướng, i18n, vai trò, overlay, đo thao tác), `icons.js`, `data.js`, `prefs.js` (kho cài đặt theo phạm vi), `live.js` (họp trực tiếp), `devices.js`, `tasks.js`, `flows.js`; `manifest.js` + `stories.js` do script sinh |
| `tools/` | `build_manifest.py` (quét meta, sinh manifest + `COVERAGE.md`), `lint_screens.py` (meta, i18n, icon, JS), `sweep.html` (mở `tools/sweep.html?w=360&h=640` để quét hàng loạt lỗi JS/vùng chạm/tràn ngang mọi trạng thái) |
| `GUIDE.md` | Hợp đồng viết màn hình, danh mục ID, thuộc tính JS |
| `UX-FINDINGS.md` | Điều rút ra khi dựng: quy tắc thao tác, điểm dễ sai, giả định cần xác nhận |
| `MAPPING.md` | Ánh xạ mã prototype ↔ mã SCR chính thức (mã chính thức thắng), khoảng trống hai chiều |
| `SECURITY-SCAN.md` | Kết quả quét secret/URL/PII trước khi push (T205sf) |
| `COVERAGE.md` | Story nào đã có màn hình nào (sinh tự động) |

## Thêm/sửa màn hình
1. Copy `screens/_template.html` vào `screens/<khu>/<slug>.html`, điền `scr-*` meta. 2. `python3 tools/build_manifest.py && python3 tools/lint_screens.py screens/<khu>`. Đọc `GUIDE.md`.
