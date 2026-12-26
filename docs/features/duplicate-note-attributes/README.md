# Bản sao ghi chú giữ màu, biểu tượng, thẻ ở máy khác (tìm thấy ở Q279)

Thao tác tạo chỉ gửi nội dung nên máy khác thấy bản nhân bản mất màu, biểu tượng và thẻ; "giữ thành ghi chú mới" mất màu.
Nay gửi kèm các thuộc tính đó (`noteCreatePayload`); "giữ thành ghi chú mới" cũng giữ biểu tượng và thẻ (chuyển sang không gian riêng thì bỏ thẻ, vì thẻ thuộc không gian cũ).

Ghi chú đã nhân bản trước bản sửa vẫn thiếu trên máy chủ; đặt lại màu/thẻ một lần thì đúng. Không đổi giao diện, không cần deploy.
