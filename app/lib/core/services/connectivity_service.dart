import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Có mạng khi có ít nhất một đường kết nối khác `none`.
/// Lưu ý: chỉ biết thiết bị có "đường ra" (Wi-Fi/di động...), không biết Wi-Fi đó có ra được Internet hay không; thao tác cần máy chủ
/// vẫn phải xử lý lỗi mạng (xem notifier `_guard`), `offlineProvider` chỉ quyết định banner và nút bị khóa.
bool isOnlineFrom(List<ConnectivityResult> results) => results.any((r) => r != ConnectivityResult.none);

/// Loại mạng hiện tại: Wi-Fi (kể cả Ethernet), di động, hoặc không có.
enum NetworkKind { wifi, cellular, none }

/// Wi-Fi/Ethernet nếu có; chỉ di động hoặc kết nối "khác" (VPN, Bluetooth...) thì tính là di động (thận trọng với dữ liệu); không có gì thì none.
NetworkKind networkKindFrom(List<ConnectivityResult> results) {
  final real = results.where((r) => r != ConnectivityResult.none).toList();
  if (real.isEmpty) return NetworkKind.none;
  if (real.any((r) => r == ConnectivityResult.wifi || r == ConnectivityResult.ethernet)) return NetworkKind.wifi;
  return NetworkKind.cellular;
}

/// Trạng thái mạng của thiết bị. Bọc plugin để thay được trong test (xem `FakeConnectivityService`).
abstract class ConnectivityService {
  /// Kiểm tra một lần, ngay bây giờ.
  Future<bool> isOnline();

  /// Chỉ phát khi trạng thái ĐỔI (lọc trùng); không phát giá trị ban đầu.
  Stream<bool> get onChanged;

  /// Loại mạng hiện tại.
  Future<NetworkKind> kind();

  /// Chỉ phát khi loại mạng ĐỔI.
  Stream<NetworkKind> get onKindChanged;
}

/// Cài đặt thật bằng `connectivity_plus`. Plugin lỗi hoặc chưa cài (máy giả lập, desktop) thì coi là CÓ MẠNG: thà để người dùng thử
/// rồi gặp lỗi mạng rõ ràng còn hơn khóa nhầm mọi thao tác.
class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService({Future<List<ConnectivityResult>> Function()? check, Stream<List<ConnectivityResult>>? changes})
      : _check = check ?? (() => Connectivity().checkConnectivity()),
        // ignore: prefer_initializing_formals (tham số công khai tên `changes`, trường riêng tư `_changes`)
        _changes = changes;

  final Future<List<ConnectivityResult>> Function() _check;
  final Stream<List<ConnectivityResult>>? _changes;

  @override
  Future<bool> isOnline() async {
    try {
      return isOnlineFrom(await _check());
    } catch (_) {
      return true;
    }
  }

  /// Plugin lỗi thì coi là Wi-Fi (không chặn đồng bộ nhầm).
  @override
  Future<NetworkKind> kind() async {
    try {
      return networkKindFrom(await _check());
    } catch (_) {
      return NetworkKind.wifi;
    }
  }

  @override
  Stream<NetworkKind> get onKindChanged => (_changes ?? Connectivity().onConnectivityChanged).map(networkKindFrom).handleError((Object _) {}).distinct();

  @override
  Stream<bool> get onChanged => (_changes ?? Connectivity().onConnectivityChanged).map(isOnlineFrom).handleError((Object _) {}).distinct();
}

/// Dịch vụ mạng thật; test ghi đè bằng `FakeConnectivityService`.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) => ConnectivityPlusService());
