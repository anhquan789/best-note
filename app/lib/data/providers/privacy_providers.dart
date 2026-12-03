import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../privacy/privacy_state.dart' as ps;

const _privacyKey = 'pref.privacy';

/// Phiên bản chính sách quyền riêng tư hiện hành của app.
final privacyPolicyVersionProvider = Provider<int>((ref) => 1);

/// Lựa chọn quyền riêng tư của thiết bị (lưu cục bộ bằng shared_preferences, không cần đăng nhập, ngoại tuyến vẫn đổi được).
/// Dữ liệu lưu hỏng thì về "chưa chọn" (không gửi gì). Báo lỗi chỉ bật được khi đã đồng ý chia sẻ dữ liệu.
class PrivacyNotifier extends Notifier<ps.PrivacyState> {
  @override
  ps.PrivacyState build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_privacyKey);
    } catch (_) {}
    return ps.PrivacyState.tryParse(raw);
  }

  void choose({required bool shareUsage, required bool crashReports}) {
    state = ps.choose(state, shareUsage: shareUsage, crashReports: shareUsage && crashReports, version: ref.read(privacyPolicyVersionProvider), now: ref.read(clockProvider)());
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(_privacyKey, jsonEncode(state.toJson()));
      } catch (_) {}
    }();
  }
}

final privacyProvider = NotifierProvider<PrivacyNotifier, ps.PrivacyState>(PrivacyNotifier.new);
