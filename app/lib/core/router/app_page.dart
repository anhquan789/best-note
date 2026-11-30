import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_motion.dart';

/// Trang chuyển cảnh chuẩn của app: mờ dần + trượt nhẹ từ phải, dùng token `AppMotion.slow` và `standard`.
/// Bật "giảm chuyển động" thì thời lượng về 0 (đổi trang ngay, không hiệu ứng).
class AppPage<T> extends CustomTransitionPage<T> {
  AppPage({required super.child, super.key, super.name, super.arguments, super.restorationId, required Duration duration})
      : super(
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondary, child) {
            final curved = CurvedAnimation(parent: animation, curve: AppMotion.standard, reverseCurve: AppMotion.standard.flipped);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(position: Tween<Offset>(begin: const Offset(.06, 0), end: Offset.zero).animate(curved), child: child),
            );
          },
        );
}

/// [GoRoute] dùng [AppPage] (qua `pageBuilder`) thay cho chuyển trang mặc định của nền tảng. Mọi route trong `app_router.dart` dùng hàm này.
GoRoute appRoute({
  required String path,
  required Widget Function(BuildContext, GoRouterState) builder,
  GoRouterRedirect? redirect,
  List<RouteBase> routes = const [],
}) =>
    GoRoute(
      path: path,
      redirect: redirect,
      routes: routes,
      pageBuilder: (context, state) => AppPage<void>(key: state.pageKey, name: state.name ?? state.path, arguments: state.extra, restorationId: state.pageKey.value, duration: context.motion.slow, child: builder(context, state)),
    );
