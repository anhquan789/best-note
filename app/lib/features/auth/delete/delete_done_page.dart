import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/guards.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';

/// SCR-AUTH-DELETE-DONE — đã xóa, về màn hình đăng nhập.
class DeleteDonePage extends StatelessWidget {
  const DeleteDonePage({super.key});

  static const _lines = [
    'Hồ sơ và dữ liệu cá nhân đã bị xóa khỏi thiết bị này',
    'Đã ngắt quyền đăng nhập Google — app không còn giữ token nào của bạn',
    'Bạn đã bị loại khỏi các không gian; nội dung bạn viết ở lại cho team',
    'Việc xóa hoàn toàn trên máy chủ hoàn tất theo thời hạn trong Chính sách quyền riêng tư',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s8, AppTokens.s5, AppTokens.s6),
          child: Column(children: [
            Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.success,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: t.success.withValues(alpha: .3), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -8)],
              ),
              child: AppIcon('check', size: 36, color: t.onColor),
            ),
            const SizedBox(height: AppTokens.d22),
            Text('Tài khoản đã được xóa', textAlign: TextAlign.center, style: ts(t.ink, 26, w: FontWeight.w800, h: 1.15, ls: -0.6)),
            const SizedBox(height: AppTokens.s2),
            Text('Bạn đã được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng Team Calendar Notes.', textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.5)),
            const SizedBox(height: AppTokens.d22),
            for (final s in _lines) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s3),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.success, shape: BoxShape.circle),
                    child: AppIcon('check', size: 16, color: t.onColor),
                  ),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text(s, style: ts(t.ink, 14))),
                ]),
              ),
              const SizedBox(height: AppTokens.s2h),
            ],
            const SizedBox(height: AppTokens.s2),
            const NoteBox(
              tone: NoteTone.info,
              icon: 'info',
              text: 'Nếu đổi ý, bạn có thể đăng ký lại — nhưng đó sẽ là tài khoản mới, dữ liệu cũ không khôi phục được.',
            ),
            const SizedBox(height: AppTokens.d18),
            PillButton(label: 'Về màn hình đăng nhập', onTap: () {
              ProviderScope.containerOf(context).read(sessionProvider.notifier).signOut();
              context.go('/login');
            }),
          ]),
        ),
      ),
    );
  }
}
