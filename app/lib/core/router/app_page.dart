import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_motion.dart';

/// Chuyển cảnh trượt nhẹ + mờ dần dùng token `AppMotion` (thời lượng `slow`, đường cong `standard`).
Widget _slideFade(Animation<double> animation, Widget child) {
  final curved = CurvedAnimation(parent: animation, curve: AppMotion.standard, reverseCurve: AppMotion.standard.flipped);
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(position: Tween<Offset>(begin: const Offset(.06, 0), end: Offset.zero).animate(curved), child: child),
  );
}

/// Bộ chuyển trang dùng chung cho Android, desktop và web (đăng ký trong `buildTheme`). iOS dùng
/// `CupertinoPageTransitionsBuilder` để giữ cử chỉ vuốt-lùi từ mép trái.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.standardSet.slow;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      _slideFade(animation, child);
}

/// Trang tức thì cho "giảm chuyển động": thời lượng 0, không hiệu ứng. Chỉ dùng khi `MediaQuery.disableAnimations` bật
/// (route tùy biến không có cử chỉ vuốt-lùi, nhưng khi đó cũng không có hiệu ứng để vuốt).
class AppPage<T> extends CustomTransitionPage<T> {
  const AppPage({required super.child, super.key, super.name, super.arguments, super.restorationId})
      : super(transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero, transitionsBuilder: _none);

  static Widget _none(BuildContext c, Animation<double> a, Animation<double> s, Widget child) => child;
}

/// [GoRoute] dùng trang chuẩn của nền tảng (`MaterialPage`: iOS có vuốt-lùi, Android/khác dùng [AppPageTransitionsBuilder])
/// và chuyển sang [AppPage] tức thì khi bật giảm chuyển động. Mọi route trong `app_router.dart` dùng hàm này.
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
      pageBuilder: (context, state) {
        final child = builder(context, state);
        final name = state.name ?? state.path;
        if (MediaQuery.disableAnimationsOf(context)) {
          return AppPage<void>(key: state.pageKey, name: name, arguments: state.extra, restorationId: state.pageKey.value, child: child);
        }
        return MaterialPage<void>(key: state.pageKey, name: name, arguments: state.extra, restorationId: state.pageKey.value, child: child);
      },
    );
