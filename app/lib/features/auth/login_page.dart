import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/auth_providers.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/theme/tokens.dart';
import 'widgets/auth_widgets.dart';

String _message(AuthErrorCode code) => switch (code) {
      AuthErrorCode.network => 'Không có mạng. Kiểm tra kết nối rồi thử lại.',
      AuthErrorCode.accountDeleted => 'Tài khoản này đã bị xóa.',
      AuthErrorCode.sessionExpired => 'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.',
      AuthErrorCode.cancelled || AuthErrorCode.unknown => 'Đăng nhập chưa thành công. Hãy thử lại.',
    };

/// SCR-AUTH-LOGIN — Google/Apple qua [AuthController] (bản giả ở dev; Firebase Auth thật ở M1). Hủy không báo lỗi; lỗi mạng và lỗi lạ có thông báo.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    Future<void> signIn(AuthProviderKind kind) async {
      // TODO(M1): bản release nối Firebase Auth thật (authRepositoryProvider).
      final ok = await ref.read(authControllerProvider.notifier).signInWith(kind);
      if (!context.mounted) return;
      if (ok) {
        context.go('/consent');
        return;
      }
      final code = ref.read(authControllerProvider).error; // null khi người dùng tự hủy: không báo gì
      if (code != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_message(code))));
      }
    }
    Widget link(String s, String tab) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push('/legal?tab=$tab'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1),
            child: Text(s, style: ts(t.primary, 14, w: FontWeight.w700).copyWith(decoration: TextDecoration.underline, decorationColor: t.primary)),
          ),
        );
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s8, AppTokens.s5, AppTokens.s4),
          child: Column(
            children: [
              const AppLogo(),
              const SizedBox(height: AppTokens.s5),
              Text('Chào mừng bạn', textAlign: TextAlign.center, style: ts(t.ink, 28, w: FontWeight.w800, h: 1.12, ls: -0.7)),
              Text('Đăng nhập để cả team cùng xem lịch và ghi chú.', textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.5, ls: -0.1)),
              const SizedBox(height: AppTokens.s5),
              ProviderButton(google: true, onTap: () => signIn(AuthProviderKind.google)),
              const SizedBox(height: AppTokens.s3),
              ProviderButton(google: false, onTap: () => signIn(AuthProviderKind.apple)),
              const SizedBox(height: AppTokens.s3),
              Text('Không cần tạo mật khẩu mới. Chúng tôi chỉ nhận tên và email khi bạn cho phép.',
                  textAlign: TextAlign.center, style: ts(t.ink3, 12)),
              const SizedBox(height: AppTokens.d28),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Khi tiếp tục, bạn đồng ý với ', style: ts(t.ink3, 14)),
                  link('Điều khoản', 'terms'),
                  Text(' và ', style: ts(t.ink3, 14)),
                  link('Chính sách quyền riêng tư', 'privacy'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
