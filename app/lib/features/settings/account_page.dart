import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/auth_providers.dart';
import '../../data/repositories/auth_repository.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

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
      child: SettingsSubpage(title: SettingsStrings.accountTitle, children: [
        if (user == null)
          const NoteBox(key: Key('account-signed-out'), icon: 'user', text: SettingsStrings.accountSignedOut)
        else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
                child: Text(user.name.trim().isEmpty ? '?' : user.name.trim().substring(0, 1).toUpperCase(), key: const Key('account-initial'), style: ts(t.primary, 28, w: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              Text(user.name, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(user.email, textAlign: TextAlign.center, style: ts(t.ink2, 14)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Text(user.provider == AuthProviderKind.google ? SettingsStrings.accountViaGoogle : SettingsStrings.accountViaApple, style: ts(t.ink, 14, w: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const NoteBox(key: Key('account-no-password'), icon: 'shield', text: SettingsStrings.accountNoPassword),
        ],
      ]),
    );
  }
}
