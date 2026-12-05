// Lịch Google chỉ đọc (Gói WP-17). Logic thuần.

/// Quyền duy nhất xin từ Google: chỉ đọc lịch.
const gcalScope = 'https://www.googleapis.com/auth/calendar.readonly';
const gcalRequestedScopes = <String>[gcalScope];

enum GcalStatus { disconnected, connected, expired, revoked, error }

/// Sự kiện từ Google: kiểu RIÊNG, chỉ đọc (không có cách sửa/xóa/tạo), không phải sự kiện của không gian làm việc.
class ExternalEvent {
  const ExternalEvent({required this.id, required this.calendarId, required this.title, required this.startUtc, required this.endUtc, this.allDay = false, this.location = ''});
  final String id, calendarId, title, location;
  final DateTime startUtc, endUtc;
  final bool allDay;
}

class GcalCalendar {
  const GcalCalendar({required this.id, required this.name, this.colorIndex = 0, this.selected = true});
  final String id, name;
  final int colorIndex;
  final bool selected;
  GcalCalendar copyWith({bool? selected}) => GcalCalendar(id: id, name: name, colorIndex: colorIndex, selected: selected ?? this.selected);
}

class GcalAccount {
  const GcalAccount({required this.email, required this.connectedAtUtc});
  final String email;
  final DateTime connectedAtUtc;
}

class GcalState {
  const GcalState({this.status = GcalStatus.disconnected, this.account, this.calendars = const [], this.events = const [], this.fetchedAtUtc, this.layerVisible = true, this.hideStale = false, this.revokePending = false});
  final GcalStatus status;
  final GcalAccount? account;
  final List<GcalCalendar> calendars;
  final List<ExternalEvent> events;
  final DateTime? fetchedAtUtc;

  /// Công tắc "Hiện lớp Google trên Lịch" (chỉ trên máy này).
  final bool layerVisible;

  /// Khi kết nối hỏng: ẩn hẳn các sự kiện có thể đã cũ (mặc định chỉ để mờ kèm dấu cảnh báo).
  final bool hideStale;

  /// Đã ngắt kết nối khi ngoại tuyến: dữ liệu đã xóa ngay, việc thu hồi ở Google còn chờ có mạng.
  final bool revokePending;

  GcalState copyWith({GcalStatus? status, List<GcalCalendar>? calendars, List<ExternalEvent>? events, DateTime? fetchedAtUtc, bool? layerVisible, bool? hideStale, bool? revokePending}) => GcalState(
        status: status ?? this.status,
        account: account,
        calendars: calendars ?? this.calendars,
        events: events ?? this.events,
        fetchedAtUtc: fetchedAtUtc ?? this.fetchedAtUtc,
        layerVisible: layerVisible ?? this.layerVisible,
        hideStale: hideStale ?? this.hideStale,
        revokePending: revokePending ?? this.revokePending,
      );
}

/// Sự kiện Google không bao giờ sửa/xóa/tạo được từ app (chỉ đọc một chiều: Google → app).
bool canModifyExternal() => false;

/// Kết nối cần mạng.
bool canConnectGcal({required bool offline}) => !offline;

/// Trạng thái vừa kết nối xong.
GcalState connected({required GcalAccount account, required List<GcalCalendar> calendars, required List<ExternalEvent> events, required DateTime nowUtc}) =>
    GcalState(status: GcalStatus.connected, account: account, calendars: calendars, events: events, fetchedAtUtc: nowUtc.toUtc());

bool isStale(GcalState s) => s.status == GcalStatus.expired || s.status == GcalStatus.revoked || s.status == GcalStatus.error;

GcalState _mark(GcalState s, GcalStatus st) => s.status == GcalStatus.disconnected ? s : s.copyWith(status: st);

/// Token hết hạn / quyền bị thu hồi / Google lỗi: GIỮ dữ liệu đã nạp (đánh dấu có thể cũ), không xóa, không đụng tới lịch của không gian.
GcalState markExpired(GcalState s) => _mark(s, GcalStatus.expired);
GcalState markRevoked(GcalState s) => _mark(s, GcalStatus.revoked);
GcalState markError(GcalState s) => _mark(s, GcalStatus.error);

/// Kết nối lại sau lỗi: các lịch đã chọn được giữ nguyên, sự kiện thay bằng bản mới.
GcalState reconnected(GcalState s, {required List<ExternalEvent> events, required DateTime nowUtc}) => s.copyWith(status: GcalStatus.connected, events: events, fetchedAtUtc: nowUtc.toUtc());

/// Ngắt kết nối: XÓA tài khoản, lịch, sự kiện đã nạp và mọi lựa chọn NGAY (kể cả ngoại tuyến); [online] false thì còn việc thu hồi ở Google chờ có mạng.
GcalState disconnect(GcalState s, {required bool online}) => GcalState(revokePending: !online);

GcalState toggleCalendar(GcalState s, String id) => s.copyWith(calendars: [for (final c in s.calendars) c.id == id ? c.copyWith(selected: !c.selected) : c]);
GcalState withLayerVisible(GcalState s, bool v) => s.copyWith(layerVisible: v);
GcalState withHideStale(GcalState s, bool v) => s.copyWith(hideStale: v);

/// Lớp Google trên Lịch trong khoảng [from, to): chỉ lịch được chọn; chỉ CHỦ TÀI KHOẢN thấy ([viewerIsOwner] false ⇒ rỗng: đồng đội và cả quản trị viên đều không thấy);
/// rỗng khi chưa kết nối hoặc tắt lớp; kết nối hỏng + [GcalState.hideStale] thì ẩn. Sắp theo giờ bắt đầu.
List<ExternalEvent> overlayEvents(GcalState s, {required DateTime from, required DateTime to, bool viewerIsOwner = true}) {
  if (!viewerIsOwner || s.status == GcalStatus.disconnected || !s.layerVisible) return const [];
  if (isStale(s) && s.hideStale) return const [];
  final selected = {for (final c in s.calendars) if (c.selected) c.id};
  return [
    for (final e in s.events)
      if (selected.contains(e.calendarId) && e.startUtc.isBefore(to) && e.endUtc.isAfter(from)) e,
  ]..sort((a, b) => a.startUtc.compareTo(b.startUtc));
}
