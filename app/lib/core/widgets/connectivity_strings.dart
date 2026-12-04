/// Chuỗi của nhóm trạng thái kết nối (SCR-SYNC-OFFLINE/NEEDNET/LOADING). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class ConnectivityStrings {
  static const offlineBanner = 'Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng';
  static const updatingBanner = 'Đã có mạng — đang cập nhật…';
  static const details = 'Chi tiết';

  static String needTitle(String verb) => 'Cần mạng để $verb';
  static const needText = 'Bạn đang ngoại tuyến nên thao tác này chưa được thực hiện và chưa được ghi nhận. Kết nối mạng rồi thử lại.';
  static const understood = 'Đã hiểu';
  static const retry = 'Thử lại';

  static const noDataTitle = 'Chưa có dữ liệu trên máy, cần mạng';
  static const noDataText = 'Phần này chưa từng được tải về máy. Trang trống ở đây không có nghĩa là không có gì.';
  static const noDataAction = 'Thử khi có mạng';

  static const firstLaunchTitle = 'Lần đầu mở: chưa có dữ liệu trên máy';
  static const firstLaunchCaption = 'Đang tải dữ liệu lần đầu…';
  static const firstLaunchText = 'Cần tải về một lần. Lần sau dữ liệu đã lưu hiện ngay, mạng cập nhật sau.';

  static const helpTitle = 'Cần mạng hay không?';
  static const helpIntro = 'Chạm thử từng dòng để xem app báo gì. Thao tác cần mạng sẽ không bị ghi nhận như đã làm.';
  static const helpOnline = 'Có mạng — mọi thao tác chạy bình thường';
  static const helpOffline = 'Ngoại tuyến — chạm thử các thao tác';
  static const needNet = 'Cần mạng';
  static const doNow = 'Làm được ngay, đồng bộ sau';
  static const badgeNeed = 'Cần mạng';
  static const badgeNow = 'Ngay lập tức';
  static const permFirst = 'Nếu bạn thiếu quyền, app báo về quyền trước, không báo về mạng.';
  static String needRole(String role) => 'Cần quyền $role trở lên';
  static const resultNow = 'Làm được ngay. Thay đổi lưu trên máy và đồng bộ khi có mạng.';
  static const resultOnline = 'Có mạng nên thao tác này chạy bình thường.';
  static const back = 'Quay lại';
}
