# Không gian chung đi liền hai người (Q382)

> Nhánh `test/shared-workspace-journey` · 2026-12-28 · Thêm bài kiểm và máy chủ giả cho test; không đổi mã app. Tìm ra hai lỗi, mỗi lỗi một PR riêng (#792, #793). Cùng loạt với [`TRIAL-TO-ACCOUNT.md`](TRIAL-TO-ACCOUNT.md).

## Bài kiểm
`app/test/release/shared_workspace_journey_test.dart`, chạy cho **vi, en, ja** (khoảng 50 giây mỗi ngôn ngữ). Chế độ phát hành, DB SQLite trên đĩa, hai tài khoản (Lan là chủ, Bình), hai máy (hai thư mục, hai prefs). Hai người làm tuần tự trên cùng một bài kiểm: mỗi bên mở app, làm, tắt app, bên kia mở lên. Các việc "đổi không gian", "tạo không gian chung", "mời", "tham gia", "đổi vai", "gỡ", "rời" đều đi bằng bấm trên màn như người dùng; dữ liệu (ghi chú, thư mục, thẻ, sự kiện, việc) tạo qua kho như `trial_to_account_test.dart`.

### Máy chủ giả (`app/test/support/fake_cloud_functions.dart`)
- **`FakeCloud`**: các hàm `createWorkspace`, `createInvite`, `revokeInvite`, `previewInvite`, `acceptInvite`, `setMemberRole`, `removeMember`, `leaveWorkspace` chép luật từ `functions/src` (vai nào được quản vai nào, chủ không rời khi chưa chuyển quyền, lời mời hết hạn/hết lượt/thu hồi, đếm thành viên). Mỗi máy một cổng gắn với uid người đang đăng nhập.
- **`RulesDocStore`**: kho của một người, chặn như `firestore.rules` cho không gian chung: đọc cần là thành viên; ghi dữ liệu cần vai chủ/quản trị/người sửa (cả ghi lẻ và ghi trong giao dịch); thành viên và lời mời không ghi từ máy khách; không gian cá nhân chỉ chính chủ. Có công tắc mất mạng theo người.
- Đây là bản giả để dựng hành trình. Luật thật vẫn do `functions/src/*.test.ts` và job `emulator` kiểm; nếu hai bên lệch nhau thì bài này không phát hiện được.

| Bước | Kiểm |
|---|---|
| 1. Lan đăng ký, mở bộ chuyển không gian, **tạo "Team"** | Máy chủ có đúng một không gian chung, Lan là chủ duy nhất |
| 2. Lan **tạo liên kết mời** vai người sửa (qua màn Mời) | Lời mời lưu trên máy chủ với vai `editor` |
| 3. Bình đăng ký, mở liên kết, **trượt để tham gia** | Bình là người sửa; app mở đúng không gian vừa vào; chưa có gì; không lẫn dữ liệu cá nhân |
| 4. Mỗi người tạo đủ năm loại dữ liệu, đồng bộ, người kia mở lên | Hai bên thấy giống nhau từng loại; danh sách ghi chú không hiện "Thành viên cũ" cho ai; máy chủ: ghi chú ở không gian chung, **không có ở không gian cá nhân của ai** |
| 5. Bình **mất mạng** gõ thêm vào ghi chú của mình (chưa gửi); Lan **đổi Bình sang chỉ xem** (qua màn) | Máy chủ có vai `viewer` |
| 6. Bình có mạng lại, mở app | Bình thấy mình là chỉ xem; chữ chưa gửi **vẫn còn trên máy**, máy chủ **không nhận**; thay đổi bị từ chối được giữ để sao chép (thẻ "Thay đổi của bạn bị từ chối"); màn sửa có biểu ngữ "chỉ xem" và mọi ô nhập khóa |
| 7. Lan **gỡ Bình** (qua màn, xác nhận) | Máy chủ không còn Bình ở thành viên lẫn chỉ mục; số thành viên về 1; Bình mở lại không thấy không gian chung, không chuyển vào được, không gian cá nhân không lẫn dữ liệu chung |
| 8. Lan **mời lại**; Bình mở liên kết mới và tham gia | Bình lại là người sửa và thấy đủ dữ liệu chung |
| 9. Bình **rời không gian** (qua màn, xóa bản trên máy); Lan mở lên | Máy chủ chỉ còn Lan; Bình về danh sách ghi chú; dữ liệu chung còn nguyên cho Lan; Lan (chủ duy nhất) **không rời được** (màn báo phải chuyển quyền hoặc xóa); không gian cá nhân của Lan không có ghi chú của không gian chung |

Mỗi bước còn kiểm không có ngoại lệ chưa bắt và không có chữ "giả lập", "Thành viên cũ", "tính năng chưa có" trên màn đang xem.

## Thử phá
- Cho `canEdit` ở màn sửa luôn đúng: bài đỏ ở bước 6 ("màn sửa báo chỉ xem"). Đã trả lại.
- Trước khi có #793, bước 4 đỏ vì ghi chú của thành viên khác hiện "Thành viên cũ".

## Lỗi tìm ra (mỗi lỗi một PR)
1. **#792** `fix/subpage-toast`: màn Cài đặt không gian, Vai trò và quyền, Chi tiết thành viên chạy không có `Scaffold` (màn trong khung có thanh tab thì có sẵn), nên mọi thông báo của chúng (kết quả, "Hoàn tác" sau đổi vai, lỗi) không hiện. Bản debug ném lỗi, bản phát hành lặng lẽ không hiện gì.
2. **#793** `fix/shared-note-author`: ghi chú của thành viên khác ở không gian chung hiện "Thành viên cũ" (tác giả chỉ tra ở bảng thành viên trên máy). Nhánh nối tiếp #789.

Hành trình này chạy xanh khi đã có cả hai bản sửa (nhánh này gộp #792 và #793). Merge #792, #789, #793 trước.

## Chưa kiểm (ghi để làm sau)
- **Bị gỡ khi đang mở app**: bài chỉ gỡ khi Bình đã tắt app. Hai người dùng thật có thể cùng mở; ở đây tuần tự vì một bài kiểm chỉ dựng một app một lúc.
- Chuyển quyền chủ sở hữu, xóa không gian, đổi vai sang quản trị viên/người bình luận, giới hạn thành viên và lời mời của gói: đã có test riêng ở từng phần, chưa nằm trong hành trình này.
- Đồng bộ thời gian thực (`watch`) giữa hai máy đang mở cùng lúc.
- Luật Firestore và Functions thật (bản giả ở trên chỉ chép luật).
