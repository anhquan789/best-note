# Tìm kiếm trong toàn bộ nội dung ghi chú (Q252)

**Lỗi:** tìm ghi chú chỉ dò tiêu đề, thẻ và 140 ký tự đầu: từ nằm sâu hơn thì báo "Không có kết quả".

**Sửa:**
- Màn Tìm kiếm nạp toàn văn của không gian đang mở (`noteBodiesProvider`); danh sách Ghi chú không nạp thêm gì.
- Đoạn trích lấy quanh chỗ khớp đầu tiên, có tô sáng.
- Ghi chú khóa chỉ khớp tiêu đề, không trích nội dung, không khớp theo thẻ (kể cả khi đang cho hiện xem trước ở danh sách).
- Thùng rác và không gian khác không hiện. Không đổi schema.

**Kiểm:** `app/test/search/search_full_text_test.dart` (Drift thật), `app/test/perf/search_full_text_perf_test.dart` (1.000 ghi chú dài dưới 200 ms).

**Chưa làm:** `NoteSearchIndex` (`lib/data/search/note_search_index.dart`) vẫn chỉ được test dùng, app không dùng.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/ket-qua-sang.png) | ![](screenshots/ket-qua-toi.png) |
