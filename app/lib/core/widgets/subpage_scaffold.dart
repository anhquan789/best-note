import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';

/// Khung chung cho màn con (Cài đặt, quản trị không gian…): thanh tiêu đề có nút quay lại + nội dung cuộn.
/// Quay lại: pop nếu có, không thì về [fallbackRoute].
class SubpageScaffold extends StatelessWidget {
  const SubpageScaffold({super.key, required this.title, this.children = const [], this.slivers, required this.backLabel, this.fallbackRoute = '/settings'});
  final String title, backLabel, fallbackRoute;
  final List<Widget> children;

  /// Danh sách dài dựng lười: thay cho [children] khi có; chỉ dựng các dòng gần màn hình.
  final List<Widget>? slivers;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Có `Scaffold` để thông báo (kết quả, "Hoàn tác", lỗi) của màn con có nơi hiện; không co theo bàn phím như khi chưa có.
    return Scaffold(
      backgroundColor: t.bg,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          // Chữ lớn: tiêu đề xuống dòng, thanh cao lên (không cắt chữ, Q347).
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            child: Row(children: [
              Semantics(
                button: true,
                label: backLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go(fallbackRoute),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
            ]),
          ),
          Expanded(
            child: slivers == null
                ? ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6), children: children)
                : CustomScrollView(slivers: [SliverPadding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6), sliver: SliverMainAxisGroup(slivers: slivers!))]),
          ),
        ]),
      ),
    );
  }
}
