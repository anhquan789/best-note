import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../privacy/privacy_state.dart';

/// Phiên bản chính sách quyền riêng tư hiện hành của app.
final privacyPolicyVersionProvider = Provider<int>((ref) => 1);

/// Lựa chọn quyền riêng tư của thiết bị (lưu cục bộ, không cần đăng nhập).
class PrivacyNotifier extends Notifier<PrivacyState> {
  @override
  PrivacyState build() => throw UnimplementedError();

  void choose({required bool shareUsage, required bool crashReports}) => throw UnimplementedError();
}

final privacyProvider = NotifierProvider<PrivacyNotifier, PrivacyState>(PrivacyNotifier.new);
