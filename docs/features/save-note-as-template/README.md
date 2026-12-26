# Q270: lưu ghi chú đang mở thành mẫu

Trình soạn thảo › Thêm › "Lưu thành mẫu": đặt tên (gợi ý sẵn tiêu đề ghi chú) rồi lưu vào mẫu của không gian đang mở.

- Từ Người chỉnh sửa và khi ghi chú không khóa.
- Giữ mọi loại khối (tiêu đề mục, tiêu đề phụ, đoạn, đơn cách, việc, bảng), định dạng chữ và màu tô. Việc trong mẫu luôn chưa xong.
- Không kèm tệp đính kèm, bình luận và người được giao; bảng lưu nói rõ điều này.

## Tương thích

`TemplateBlock.kind` vẫn chỉ có bốn loại cũ. Kiểu thật và định dạng nằm ở trường phụ (`style`, `spans`, `highlight`, `cells`, `headerRow`), nên bản app cũ đọc được mẫu mới và thấy đoạn văn thường; bảng hiện thành chữ. Nếu bản cũ đồng bộ rồi ghi lại mẫu đó thì phần định dạng có thể mất.

Chuỗi mới `tplSave*`, `tplSavedFromNote`, `tplSavedView` (vi/en/ja) chờ chủ dự án duyệt.

Ảnh (khối chữ đơn cách hiện ô vuông do phông của test):

| | Sáng | Tối |
|---|---|---|
| Menu Thêm | ![](screenshots/menu-sang.png) | ![](screenshots/menu-toi.png) |
| Bảng lưu | ![](screenshots/bang-luu-sang.png) | ![](screenshots/bang-luu-toi.png) |
