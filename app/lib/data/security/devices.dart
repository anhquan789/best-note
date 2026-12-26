// Thiết bị đã đăng nhập (SCR-SET-DEVICES). Logic thuần.

enum DevicePlatform { ios, android, web }

class SignedInDevice {
  const SignedInDevice({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastActiveUtc,
    this.place = '',
    this.isCurrent = false,
  });
  final String id, name, place;
  final DevicePlatform platform;
  final DateTime lastActiveUtc;

  /// Máy đang cầm: không bao giờ đăng xuất được từ danh sách này (đăng xuất ở Tài khoản).
  final bool isCurrent;
}

/// Máy này lên đầu, còn lại mới dùng gần đây nhất trước. Không đổi danh sách gốc.
List<SignedInDevice> sortDevices(List<SignedInDevice> src) {
  final l = [...src];
  l.sort((a, b) {
    if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
    return b.lastActiveUtc.compareTo(a.lastActiveUtc);
  });
  return l;
}

List<SignedInDevice> otherDevices(List<SignedInDevice> src) => [
  for (final d in sortDevices(src))
    if (!d.isCurrent) d,
];

/// Đăng xuất máy khác cần mạng; máy đang cầm thì không bao giờ.
bool canSignOutDevice(SignedInDevice d, {required bool offline}) =>
    !d.isCurrent && !offline;
