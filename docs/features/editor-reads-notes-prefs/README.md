# Q88: trình soạn thảo đọc cài đặt Ghi chú

> Nhánh: `feat/editor-reads-notes-prefs` · Ngày: 2026-12-11 · Gói: WP-15/WP-02 · Màn: `SCR-SET-NOTES` (cài đặt) → trình soạn thảo `SCR-EDITOR` (nơi áp dụng)

## Thay đổi
Trình soạn thảo (`editor_page.dart`) đọc `notesPrefsProvider` (nối tiếp Q85):
- **Cỡ chữ** (85 / 100 / 115 / 130%): ô chữ của khối nội dung được bọc `MediaQuery` với `textScaler` = cỡ chữ hệ thống × cỡ chữ của cài đặt (token cỡ chữ không đổi; 200% hệ thống × 130% = 260%). Tính cả vào độ cao hàng của ghi chú dài (`longRowExtent`).
- **Giãn dòng** (140 / 165 / 190): áp cho đoạn văn, việc và khối mã; đề mục giữ giãn dòng riêng. Mặc định theo cài đặt là 1,65 (trước đây cố định 1,5).
- **Gõ [] tự thành checklist**: khi bật, đoạn văn thường bắt đầu bằng `[]`, `[ ]` hoặc `[x]` tự thành việc (bỏ tiền tố, `[x]` là đã xong), đúng quy tắc phần "Thử ngay" ở màn cài đặt (`autoChecklistOf`); không cắt ngang khi bộ gõ đang soạn dở; đề mục/việc/khối khác không bị đổi. Tắt thì giữ nguyên chữ.
- **Kiểm tra chính tả**: `spellCheckFor` tắt theo cài đặt, hoặc khi hệ điều hành không có dịch vụ kiểm tra.
- Đổi cài đặt khi trình soạn thảo đang mở thì áp dụng ngay. Không thêm chuỗi ARB. `openLast` (mở lại ghi chú đang sửa dở) để lát riêng như backlog cho phép.

## Quyết định lệch backlog
Backlog ghi "gõ `- ` không đổi thành checklist". Quy tắc thật của cài đặt (chữ hướng dẫn và phần "Thử ngay") là gõ `[]`/`[x]`, và `- ` không bao giờ là checklist; test kiểm cả hai (`[]` đổi khi bật / không đổi khi tắt, `- ` không đổi ở cả hai trạng thái).

## Kiểm thử (`test/editor/editor_notes_prefs_test.dart`, viết trước)
Mặc định (100% / 1,65); đổi cỡ chữ và giãn dòng khi đang mở; nhân với cỡ chữ hệ thống; đề mục giữ giãn dòng riêng; `[]` / `[x]` thành việc (đúng chữ, đúng trạng thái xong) khi bật, giữ nguyên khi tắt; `- ` và đề mục không đổi; `spellCheckFor` bật/tắt; tắt chính tả ở cài đặt; 200% nền tối với 130%/190% không tràn.

## Ảnh chụp
Ghi chú "顧客インタビューまとめ" trong trình soạn thảo, iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | cỡ chữ 130% giãn dòng 190%: ![](screenshots/editor-large-vi-light.png) | cỡ chữ 85% giãn dòng 140%: ![](screenshots/editor-small-vi-dark.png) |
| ja | cỡ chữ 130% giãn dòng 190%: ![](screenshots/editor-large-ja-light.png) | cỡ chữ 85% giãn dòng 140%: ![](screenshots/editor-small-ja-dark.png) |

## Giới hạn
- Tiêu đề ghi chú và đề mục chưa theo cỡ chữ của cài đặt (chỉ khối nội dung, đúng mô tả "chỉ đổi chữ trong ghi chú").
- Kiểm tra chính tả thật phụ thuộc dịch vụ của hệ điều hành nên test chỉ kiểm cấu hình; trên simulator không có dịch vụ này.
- Golden của trình soạn thảo vẫn khớp trong ngưỡng dung sai dù giãn dòng mặc định đổi 1,5 → 1,65.
