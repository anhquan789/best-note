/// Chuỗi của ba màn hủy diệt: chuyển quyền chủ sở hữu, xóa không gian, rời không gian.
class WsDangerStrings {
  static const back = 'Quay lại';
  static const offline = 'Cần có mạng — chưa có gì thay đổi, mọi thứ giữ nguyên.';
  static const forbidden = 'Chỉ Chủ sở hữu mới dùng được mục này.';
  static const errorGeneric = 'Chưa làm được. Chưa có gì thay đổi, hãy thử lại khi có mạng.';

  // Chuyển quyền: chọn người.
  static const transferTitle = 'Chuyển quyền chủ sở hữu';
  static const transferLead = 'Chọn thành viên sẽ trở thành Chủ sở hữu mới. Bạn sẽ trở thành Quản trị viên.';
  static const transferEmpty = 'Chưa có thành viên nào khác';
  static const transferEmptyText = 'Hãy mời ai đó vào không gian trước khi chuyển quyền.';
  static const inviteCta = 'Mời thành viên';

  // Chuyển quyền: xác nhận.
  static const confirmTitle = 'Xác nhận chuyển quyền';
  static const changesHead = 'Điều gì sẽ thay đổi';
  static String becomesOwner(String name) => '$name trở thành Chủ sở hữu';
  static const youBecomeAdmin = 'Bạn trở thành Quản trị viên';
  static const irreversible = 'Sau khi chuyển, bạn không tự lấy lại được. Chỉ Chủ sở hữu mới có thể chuyển quyền lại.';
  static const hold = 'Giữ để chuyển quyền';
  static const holding = 'Tiếp tục giữ…';
  static const holdHint = 'Giữ khoảng 1,5 giây (hoặc giữ phím Enter). Thả sớm sẽ hủy.';
  static const pickOther = 'Chọn người khác';
  static const toSettings = 'Về cài đặt';
  static const invalidTarget = 'Người này không còn là thành viên khác của không gian. Hãy chọn người khác.';
  static String transferred(String name) => 'Đã chuyển quyền cho $name';

  // Xóa.
  static const deleteTitle = 'Xóa không gian làm việc';
  static String membersCount(int n) => '$n thành viên';
  static const whatHappens = 'Điều gì sẽ xảy ra';
  static const deleteEffects = [
    'Toàn bộ ghi chú, lịch và thành viên bị xóa theo chính sách giữ dữ liệu.',
    'Các thành viên khác sẽ nhận được thông báo; mục này biến khỏi danh sách của họ.',
    'Bạn còn hoàn tác được trong 7 ngày kể từ lúc xóa.',
  ];
  static const justLeave = 'Chỉ muốn rời đi?';
  static const justLeaveText = 'Chuyển quyền chủ sở hữu để team vẫn còn dữ liệu.';
  static const transferCta = 'Chuyển quyền';
  static const typeName = 'Gõ đúng tên để xác nhận';
  static const typeNameHint = 'Phân biệt hoa thường.';
  static const deleteForever = 'Xóa không gian';
  static String deletedTitle(String name) => 'Đã xóa “$name”';
  static String undoLeft(String label) => 'Hoàn tác được trong thời hạn: $label.';
  static const undo = 'Hoàn tác';
  static const switchOther = 'Chọn không gian khác';
  static const undone = 'Đã hoàn tác. Không gian vẫn còn nguyên.';

  // Rời.
  static const leaveTitle = 'Rời không gian làm việc';
  static String leaveHead(String name) => 'Rời khỏi “$name”?';
  static const blockedTitle = 'Chủ sở hữu chưa thể rời ngay';
  static const blockedTransfer = 'Chuyển quyền cho thành viên khác';
  static const blockedTransferSub = 'Khuyên dùng — team vẫn giữ dữ liệu, bạn trở thành Quản trị viên rồi rời.';
  static const blockedDelete = 'Xóa không gian làm việc';
  static const blockedDeleteSub = 'Toàn bộ ghi chú, lịch, thành viên bị xóa.';
  static const blockedOnly = 'Bạn là thành viên duy nhất nên chỉ có thể xóa không gian này.';
  static const whenLeave = 'Khi bạn rời';
  static const leaveEffects = [
    ('Không còn thấy dữ liệu của team', 'Mục này biến khỏi danh sách của bạn.'),
    ('Ghi chú bạn đã viết vẫn ở lại', 'Team vẫn đọc và sửa được.'),
    ('Muốn quay lại phải được mời lại', 'Liên kết mời cũ không còn dùng cho bạn.'),
  ];
  static const wipeLocal = 'Xóa dữ liệu đã tải trên máy này';
  static const wipeLocalSub = 'Thay đổi chưa đồng bộ cũng sẽ mất.';
  static const understand = 'Tôi hiểu và muốn rời';
  static const stay = 'Ở lại';
  static const leave = 'Rời khỏi';
  static const left = 'Đã rời không gian';
  static const notMember = 'Bạn không còn là thành viên của không gian này.';
}
