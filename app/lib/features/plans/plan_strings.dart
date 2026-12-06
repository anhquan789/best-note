import '../../data/plans/plans.dart';

/// Chuỗi của nhóm màn Gói (SCR-PLAN-CURRENT/LIMIT/UPGRADE). TODO(i18n): chuyển sang ARB.
abstract final class PlanStrings {
  static const back = 'Quay lại';
  static const soon = 'Màn này sẽ có ở bước sau';
  static const free = 'Miễn phí';
  static const team = 'Team';
  static const g1 = 'Chờ G1 — Số liệu minh họa, chưa chốt giá · chỉ có hiệu lực nếu G1 chọn phát hành 1.0 có gói trả phí';

  // Gói hiện tại
  static const currentTitle = 'Gói';
  static const currentPlan = 'Gói hiện tại';
  static const planLimits = 'Giới hạn gói';
  static const offline = 'Ngoại tuyến — đang hiện thông tin gói đã tải lần gần nhất, có thể chưa mới';
  static const overBanner = 'Team đang vượt giới hạn của gói Miễn phí (do hạ gói). Dữ liệu vẫn nguyên và đọc được; chỉ việc thêm mới bị chặn.';
  static const noUsage = 'Bạn chỉ xem được tên gói của team. Mức đang dùng chỉ Chủ sở hữu và Quản trị viên thấy. Cần biết thêm thì hỏi họ.';
  static const ownerOnly = 'Chỉ Chủ sở hữu mới mua hoặc quản lý gói. Bạn xem được giới hạn và mức dùng.';
  static const upgrade = 'Nâng cấp';
  static const manage = 'Quản lý đăng ký';
  static const restore = 'Khôi phục giao dịch mua';
  static const errorTitle = 'Chưa tải được thông tin gói';
  static const errorText = 'Dữ liệu trong app vẫn an toàn. Thử lại khi có mạng.';
  static const retry = 'Thử lại';
  static const unavailableTitle = 'Gói chưa khả dụng';
  static const unavailableText = 'Gói và thanh toán chưa khả dụng ở bản này. Dữ liệu của bạn không bị giới hạn.';
  static const tryInvite = 'Mời thêm một thành viên';
  static const tryInviteHint = 'Thanh giới hạn đầy dần; chạm giới hạn thì app chặn và giải thích.';
  static const roomLeft = 'Còn chỗ để mời thêm';
  static const meterOk = 'Còn thoải mái';
  static const meterNear = 'Sắp đạt giới hạn';
  static const meterFull = 'Đã đạt giới hạn — chặn thêm mới';
  static const members = 'Thành viên';
  static const workspaces = 'Không gian làm việc';
  static const storage = 'Dung lượng';
  static const history = 'Lịch sử phiên bản';

  // Nâng cấp
  static const upgradeTitle = 'Nâng cấp gói';
  static const upgradeOffline = 'Ngoại tuyến — cần có mạng để nâng cấp';
  static const upgradeOwnerOnly = 'Chỉ Chủ sở hữu mới nâng cấp được. Hãy nhờ Chủ sở hữu nâng cấp gói giúp team.';
  static const backToSettings = 'Quay lại Cài đặt';
  static const upgradeUnavailable = 'Thanh toán chưa khả dụng ở bản này. Gói và giá sẽ có khi có quyết định G1.';
  static const upgradeIntro = 'Một gói trả phí cho cả team. Giới hạn cao hơn; dữ liệu đã có không bao giờ bị khóa.';
  static const compare = 'Bảng so sánh';
  static const alwaysFree = 'Đọc, xuất và khôi phục luôn miễn phí';
  static const recommended = 'Khuyên dùng';
  static const chooseTeam = 'Chọn gói Team';
  static const switched = 'Đã chuyển sang gói Team';
  static const priceTbd = 'Giá chưa công bố';

  // Chạm giới hạn
  static const limitOffline = 'Ngoại tuyến — nội dung bạn tạo vẫn được giữ trên máy và đồng bộ khi có mạng';
  static const yourData = 'Dữ liệu của bạn';
  static const noLoss = 'Không mất gì cả.';
  static const stillThere = 'Mọi ghi chú, sự kiện, bình luận vẫn nguyên.';
  static const stillWorks = 'Vẫn đọc, sửa, bình luận và xuất dữ liệu như bình thường.';
  static const youCan = 'Bạn có thể';
  static const upgradeTeam = 'Nâng cấp gói Team';
  static const cleanup = 'Dọn bớt để có chỗ';
  static const askOwner = 'Hãy nhờ Chủ sở hữu hoặc Quản trị viên';
  static const copyMessage = 'Sao chép lời nhắn';
  static const copied = 'Đã sao chép lời nhắn';
  static const ownerMessage = 'Team mình đã chạm giới hạn gói. Nhờ Chủ sở hữu nâng cấp gói giúp mình nhé.';
  static const limitOwnerOnly = 'Chỉ Chủ sở hữu mới nâng cấp được. Bạn có thể dọn bớt hoặc nhờ Chủ sở hữu.';

  static String limitTitle(LimitKind k) => switch (k) {
        LimitKind.members => 'Đã đạt giới hạn thành viên',
        LimitKind.workspaces => 'Đã đạt giới hạn không gian',
        LimitKind.storage => 'Đã đạt giới hạn dung lượng',
      };
  static String overflow(int n) => '$n mục bạn tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ. Chúng không mất: app giữ lại cho bạn. Dọn bớt hoặc nâng cấp rồi đồng bộ lại.';
  static String planName(PlanId p) => p == PlanId.team ? team : free;
  static String kindName(LimitKind k) => switch (k) { LimitKind.members => members, LimitKind.workspaces => workspaces, LimitKind.storage => storage };
  static String historyDays(int d) => d >= 365 && d % 365 == 0 ? 'giữ ${d ~/ 365} năm gần nhất' : 'giữ $d ngày gần nhất';
}
