import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/auth_providers.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/theme/tokens.dart';
import 'widgets/auth_widgets.dart';

String _message(BuildContext context, AuthErrorCode code) => switch (code) {
      AuthErrorCode.network => context.l10n.authLoginErrNetwork,
      AuthErrorCode.accountDeleted => context.l10n.authLoginErrDeleted,
      AuthErrorCode.sessionExpired => context.l10n.authLoginErrExpired,
      AuthErrorCode.cancelled || AuthErrorCode.unknown => context.l10n.authLoginErrUnknown,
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
          ..showSnackBar(SnackBar(content: Text(_message(context, code))));
      }
    }
    Widget link(String s, String tab) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push('/legal?tab=$tab'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1),
            child: Text(s, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700).copyWith(decoration: TextDecoration.underline, decorationColor: t.primary)),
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
              Text(context.l10n.authLoginTitle, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.12, ls: -0.7)),
              Text(context.l10n.authLoginLead, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5, ls: -0.1)),
              const SizedBox(height: AppTokens.s5),
              if (ref.watch(localAuthModeProvider)) ...[
                KeyedSubtree(key: const Key('login-local'), child: PillButton(label: context.l10n.authLoginLocalButton, leading: 'user', onTap: () => signIn(AuthProviderKind.local))),
                const SizedBox(height: AppTokens.s3),
                KeyedSubtree(key: const Key('login-local-note'), child: Text(context.l10n.authLoginLocalNote, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
              ] else ...[
                ProviderButton(google: true, onTap: () => signIn(AuthProviderKind.google)),
                const SizedBox(height: AppTokens.s3),
                ProviderButton(google: false, onTap: () => signIn(AuthProviderKind.apple)),
                const SizedBox(height: AppTokens.s3),
                Text(context.l10n.authLoginNoPassword, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs)),
              ],
              const SizedBox(height: AppTokens.d28),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(context.l10n.authLoginAgreePre, style: ts(t.ink3, AppTokens.tSm)),
                  link(context.l10n.authLegalTabTerms, 'terms'),
                  Text(context.l10n.authLoginAnd, style: ts(t.ink3, AppTokens.tSm)),
                  link(context.l10n.authLoginPrivacyLink, 'privacy'),
                  Text(context.l10n.authLoginAgreePost, style: ts(t.ink3, AppTokens.tSm)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
