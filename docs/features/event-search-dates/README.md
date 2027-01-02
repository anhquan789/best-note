# Ngày trong kết quả Tìm kiếm sự kiện (Q306)

Từ Q299 Tìm kiếm thấy sự kiện của mọi năm, nên mỗi dòng kết quả phải cho biết đúng ngày.

- Sự kiện khác năm nay ghi đủ năm, đúng thứ tự vi/en/ja (`CalendarLabels.dayInYear`, dùng chung với bảng "Gắn vào sự kiện khác").
- Sự kiện lặp hiện và mở lần gần hôm nay nhất; chuỗi đã hết từ lâu thì là lần cuối (`data/meeting/nearest_occurrence.dart`). Bảng gắn lại dùng cùng cách tính.
- Lần gần nhất tính một lần cho mỗi bộ dữ liệu, không tính lại mỗi phím gõ.
- Cùng điểm khớp thì sự kiện gần hôm nay đứng trước.

| Sáng | Tối |
|---|---|
| ![](screenshots/ket-qua-sang.png) | ![](screenshots/ket-qua-toi.png) |
