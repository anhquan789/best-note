# Q291: ghi chú ngày và chế độ họp khi ghi chú vào thùng rác

Dùng lại dải báo, `NoteFateSource` và chuỗi `edGone*` của trình soạn (Q287). Không thêm chuỗi mới.

- **Ghi chú ngày:** đang có chữ chưa lưu mà ghi chú vào thùng rác thì giữ chữ, hiện dải báo có "Khôi phục"; khôi phục xong thì lưu tiếp. Bị xóa hẳn thì "Giữ thành ghi chú mới" tạo lại ghi chú của ngày đó từ chữ đang có. Không có chữ chờ lưu thì như cũ (báo ghi chú không còn).
- **Chế độ họp:** quyết định, việc, tóm tắt ghi trong lúc ghi chú ở thùng rác được giữ và ghi vào sau khi khôi phục. Bị xóa hẳn thì giữ được thành ghi chú mới kèm phần chưa ghi.
- Còn chữ chưa lưu thì rời màn, đổi ngày (nút, vuốt) hay sang lịch đều hỏi lại.
- Người chỉ xem không có nút Khôi phục.

Giới hạn: khi khôi phục, ghi chú ngày lưu chữ đang soạn đè lên bản trong kho, như hành vi xung đột sẵn có của màn này. Đóng hẳn app lúc còn chữ chờ thì chữ mất. Chưa thử với hai máy thật.

Ảnh chế độ họp: đồng hồ hiện thành ô vuông vì phông mono không được nạp trong test.

| | Sáng | Tối |
|---|---|---|
| Ghi chú ngày | ![](screenshots/ghi-chu-ngay-sang.png) | ![](screenshots/ghi-chu-ngay-toi.png) |
| Chế độ họp | ![](screenshots/che-do-hop-sang.png) | ![](screenshots/che-do-hop-toi.png) |
