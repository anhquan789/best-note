import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/auth_providers.dart';
import '../../data/repositories/auth_repository.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';

/// SCR-SET-ACCOUNT — người dùng đang đăng nhập và nhà cung cấp (Google/Apple). Tài khoản không có mật khẩu riêng.
/// TODO: sức khỏe tài khoản, phiên đăng nhập, liên kết thêm nhà cung cấp, xóa tài khoản (cần Firebase Auth thật).
class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final user = ref.watch(currentAccountProvider);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsAccountTitle, children: [
        if (user == null)
          NoteBox(key: Key('account-signed-out'), icon: 'user', text: context.l10n.settingsAccountSignedOut)
        else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(children: [
              Container(
                width: AppTokens.d72,
                height: AppTokens.d72,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
                child: Text(user.name.trim().isEmpty ? '?' : user.name.trim().substring(0, 1).toUpperCase(), key: const Key('account-initial'), style: ts(t.primary, AppTokens.tDisplay, w: FontWeight.w800)),
              ),
              const SizedBox(height: AppTokens.s3),
              Text(user.name, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(user.email, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm)),
              const SizedBox(height: AppTokens.s3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1h),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Text(switch (user.provider) { AuthProviderKind.google => context.l10n.settingsAccountViaGoogle, AuthProviderKind.apple => context.l10n.settingsAccountViaApple, AuthProviderKind.local => context.l10n.settingsAccountLocal, AuthProviderKind.password => context.l10n.settingsAccountViaEmail }, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.s4),
          if (user.provider != AuthProviderKind.password) NoteBox(key: Key('account-no-password'), icon: 'shield', text: context.l10n.settingsAccountNoPassword),
        ],
      ]),
    );
  }
}
