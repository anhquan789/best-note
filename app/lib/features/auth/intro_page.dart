import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';
import '../../core/theme/app_motion.dart';

/// SCR-AUTH-INTRO — 3 slide giới thiệu, có "Bỏ qua".
/// Minh họa slide 2 và 3 là bản gần đúng (chưa đối chiếu từng pixel với prototype).
class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  final _ctrl = PageController();
  int _i = 0;

  static const _titles = ['Cả team cùng viết một ghi chú', 'Lịch và ghi chú đi liền nhau', 'Mất mạng vẫn làm việc'];
  static const _subs = [
    'Thấy con trỏ và tên người cùng sửa, không còn gửi file qua lại.',
    'Mỗi sự kiện có sẵn một trang ghi chú: chương trình, quyết định, công việc.',
    'Cứ viết và sửa; mọi thay đổi tự đồng bộ khi có mạng trở lại.',
  ];

  void _done() => context.go('/choose');

  void _next() {
    if (_i == 2) return _done();
    _ctrl.goTo(context, _i + 1);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _done,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.d14, AppTokens.s5, AppTokens.d14),
                  child: Text('Bỏ qua', style: ts(t.primary, 16, w: FontWeight.w700)),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _i = i),
                children: [
                  for (var i = 0; i < 3; i++)
                    _Slide(title: _titles[i], sub: _subs[i], art: [const _ArtCollab(), const _ArtEvent(), const _ArtOffline()][i]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.d22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: context.motion.base,
                      margin: const EdgeInsets.symmetric(horizontal: AppTokens.s1h),
                      width: i == _i ? 36 : 8,
                      height: 8,
                      decoration: BoxDecoration(color: i == _i ? t.primary : t.surface3, borderRadius: BorderRadius.circular(AppTokens.d4)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s5, 0, AppTokens.s5, AppTokens.s3),
              child: PillButton(label: _i == 2 ? 'Bắt đầu' : 'Tiếp', trailing: 'arrow_right', onTap: _next),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.title, required this.sub, required this.art});
  final String title, sub;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, cons) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.d28),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: cons.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 206,
                width: double.infinity,
                decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.d32)),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                alignment: Alignment.center,
                // Minh họa mô phỏng giao diện app, bố cục cố định nên không phóng chữ theo cỡ chữ hệ thống.
                child: MediaQuery.withNoTextScaling(child: art),
              ),
              const SizedBox(height: AppTokens.d36),
              Text(title, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.2, ls: -0.3)),
              const SizedBox(height: AppTokens.s2h),
              Text(sub, textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _cardDeco(AppTokens t) => BoxDecoration(
      color: t.surface,
      borderRadius: BorderRadius.circular(AppTokens.d18),
      border: Border.all(color: t.line),
      boxShadow: t.elev2,
    );

Widget _avatar(AppTokens t, String s, Color c, {double size = 28}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: t.surface, width: 2)),
      child: Text(s, style: ts(t.onColor, 11, w: FontWeight.w800)),
    );

class _ArtCollab extends StatelessWidget {
  const _ArtCollab();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTokens.d14, AppTokens.s3, AppTokens.d14, AppTokens.d14),
      decoration: _cardDeco(t),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            SizedBox(
              width: AppTokens.d46,
              height: AppTokens.d28,
              child: Stack(children: [
                Positioned(left: 0, child: _avatar(t, 'L', t.eventColors[3])),
                Positioned(left: 18, child: _avatar(t, '田', t.eventColors[1])),
              ]),
            ),
            const SizedBox(width: AppTokens.s1h),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.d3),
              decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: t.success.withValues(alpha: .6), shape: BoxShape.circle)),
                const SizedBox(width: AppTokens.s1h),
                Text('2 người đang xem', style: ts(t.success, 12, w: FontWeight.w700)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.s2h),
          Text('Họp kế hoạch quý 4', style: ts(t.ink, 16, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s1),
          Text('Mục tiêu: ra bản beta trước 15/12', style: ts(t.ink2, 14)),
          Text('日本語UIの確認お願い', style: ts(t.ink, 14)),
        ],
      ),
    );
  }
}

class _ArtEvent extends StatelessWidget {
  const _ArtEvent();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget task(String s, bool done) => Padding(
          padding: const EdgeInsets.only(top: AppTokens.s1h),
          child: Row(children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: done ? t.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTokens.d5),
                border: Border.all(color: done ? t.primary : t.ink3, width: 1.5),
              ),
              child: done ? AppIcon('check', size: 14, color: t.primaryInk) : null,
            ),
            const SizedBox(width: AppTokens.s2),
            Text(s, style: ts(t.ink, 13)),
          ]),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppTokens.d14, AppTokens.s3, AppTokens.d14, AppTokens.s3),
      decoration: _cardDeco(t),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 4, height: 36, decoration: BoxDecoration(color: t.eventColors[0], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
            const SizedBox(width: AppTokens.s2h),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('09:00  Họp kế hoạch quý 4', style: ts(t.ink, 14, w: FontWeight.w700)),
                Text('Phòng Sen · 3F', style: ts(t.ink3, 12)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.s2h),
          Text('Ghi chú của sự kiện', style: ts(t.ink3, 11, w: FontWeight.w700, ls: .6)),
          task('Chốt phạm vi', true),
          task('Gửi báo giá cho Kuma', false),
          task('議事録を共有する', false),
        ],
      ),
    );
  }
}

class _ArtOffline extends StatelessWidget {
  const _ArtOffline();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppTokens.d14, AppTokens.d14, AppTokens.d14, AppTokens.d14),
      decoration: _cardDeco(t),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.d5),
            decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle)),
              const SizedBox(width: AppTokens.s1h),
              Text('Đã đồng bộ', style: ts(t.success, 12, w: FontWeight.w700)),
              const SizedBox(width: AppTokens.s2),
              Text('Đang có mạng', style: ts(t.success, 12)),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
          Text('Họp kế hoạch quý 4', style: ts(t.ink, 16, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s1),
          Text('Mục tiêu: ra bản beta trước 15/12', style: ts(t.ink2, 14)),
          const SizedBox(height: AppTokens.s3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
            decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Text('Thử tắt mạng', style: ts(t.primary, 14, w: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
