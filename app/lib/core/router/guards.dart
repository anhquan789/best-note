import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Trạng thái phiên cho redirect (docs/APP-FLOW-AND-STRUCTURE.md mục 3).
/// TODO(M1): thay bằng Firebase Auth + hồ sơ người dùng thật (đồng ý, danh sách không gian).
class SessionState {
  const SessionState({this.signedIn = false, this.consented = false, this.workspaceChosen = false});
  final bool signedIn, consented, workspaceChosen;

  SessionState copyWith({bool? signedIn, bool? consented, bool? workspaceChosen}) => SessionState(
        signedIn: signedIn ?? this.signedIn,
        consented: consented ?? this.consented,
        workspaceChosen: workspaceChosen ?? this.workspaceChosen,
      );
}

class SessionNotifier extends Notifier<SessionState> {
  /// Đích deep link lưu lại khi chưa đăng nhập; đăng nhập và đồng ý xong mới đi tiếp. Không phải state để khỏi kích hoạt redirect.
  String? pendingLocation;

  /// Đã đăng nhập trong lần chạy này (khác với phiên được khôi phục): chỉ khi đó mới gợi ý thiết lập lần đầu.
  bool signedInThisRun = false;

  @override
  SessionState build() => const SessionState();

  void signIn() {
    signedInThisRun = true;
    state = state.copyWith(signedIn: true);
  }

  void consent() => state = state.copyWith(consented: true);
  void chooseWorkspace() => state = state.copyWith(workspaceChosen: true);
  /// Đăng xuất và xóa đích đã lưu để phiên sau không dùng nhầm đích của phiên trước.
  /// [keepPending] chỉ dùng khi chủ ý đặt đích rồi mới đổi tài khoản (màn lời mời).
  void signOut({bool keepPending = false}) {
    if (!keepPending) pendingLocation = null;
    signedInThisRun = false;
    state = const SessionState();
  }

  /// Lấy đích đã lưu (và xóa nó); không có thì trả [fallback].
  String takePending(String fallback) {
    final p = pendingLocation;
    pendingLocation = null;
    return p ?? fallback;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

const _public = {'/welcome', '/login', '/legal', '/session-expired'};
const _onboarding = {'/welcome', '/login', '/consent', '/intro', '/choose'};

bool _isJoin(String path) => path.startsWith('/join/');

/// Quy tắc redirect, một chỗ duy nhất:
/// 1. Chưa đăng nhập → /welcome (trừ màn công khai và /join/:token tự hiện trạng thái "cần đăng nhập").
/// 2. Đã đăng nhập chưa đồng ý → /consent.
/// 3. Đã đồng ý chưa có không gian → /choose (cho phép /intro, tạo, tham gia).
/// 4. Xong hết mà vào màn mở đầu → /notes.
/// Trả null nếu giữ nguyên. [onDeferred] nhận đích cần lưu khi bị chặn.
String? guardRedirect(SessionState s, Uri uri, {void Function(String location)? onDeferred}) {
  final path = uri.path;
  if (!s.signedIn) {
    if (_public.contains(path) || _isJoin(path)) return null;
    onDeferred?.call(uri.toString());
    return '/welcome';
  }
  if (!s.consented) {
    if (path == '/consent' || path == '/legal') return null;
    if (_isJoin(path)) onDeferred?.call(uri.toString());
    return '/consent';
  }
  if (!s.workspaceChosen) {
    // /consent vẫn được phép: ngay sau khi đồng ý, màn này còn hiện thêm một nhịp trước khi sang /intro.
    if (path == '/legal' || path == '/consent' || path == '/intro' || path == '/choose' || path.startsWith('/workspace/') || _isJoin(path)) return null;
    return '/choose';
  }
  if (_onboarding.contains(path)) return '/notes';
  return null;
}
