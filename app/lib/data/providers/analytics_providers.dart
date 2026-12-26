import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../analytics/analytics_sink.dart';
import '../privacy/privacy_state.dart';
import 'privacy_center_providers.dart';
import 'privacy_providers.dart';

/// Hệ điều hành có hạn chế theo dõi không (TODO(chờ chủ dự án): nối App Tracking Transparency khi có Firebase Analytics). Mặc định không hạn chế.
final osTrackingRestrictedProvider = Provider<bool>((ref) => false);

/// Cổng đo lường. Điều kiện gửi đọc trạng thái mới nhất mỗi lần ghi (không `watch`, để bộ nhớ sự kiện không bị tạo lại). Bản Firebase nối sau.
final analyticsSinkProvider = Provider<AnalyticsSink>(
  (ref) => LocalAnalyticsSink(
    canSend: () => canSendAnalytics(
      ref.read(privacyProvider),
      currentVersion: ref.read(privacyPolicyVersionProvider),
      flags: ref.read(remoteFlagsProvider),
      osTrackingRestricted: ref.read(osTrackingRestrictedProvider),
    ),
    now: () => ref.read(clockProvider)(),
  ),
);

/// Ghi sự kiện `app_open` một lần khi mở app (nếu được phép).
final analyticsBootProvider = Provider<void>((ref) => ref.read(analyticsSinkProvider).log('app_open'));
