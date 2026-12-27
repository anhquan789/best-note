import 'route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/account_deletion_providers.dart' show accountAuthProvider;
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../l10n/auth_error_l10n.dart';
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';

/// Chạy [action]; máy chủ đòi "vừa đăng nhập" thì mở bảng xác minh lại ngay tại chỗ, xong thì chạy lại ĐÚNG MỘT LẦN.
/// Hủy hoặc không có tài khoản thật: giữ nguyên lỗi để màn đang mở hiện như cũ. Không đăng xuất.
Future<T> runWithRecentLogin<T>(BuildContext context, WidgetRef ref, Future<T> Function() action) async {
  try {
    return await action();
  } on WorkspaceAdminException catch (e) {
    if (!context.mounted) rethrow; // đã rời trang: để người gọi báo lỗi, không đụng ref đã hủy
    final auth = ref.read(accountAuthProvider);
    if (e.error != WorkspaceAdminError.recentLoginRequired || auth == null || !context.mounted) rethrow;
    final verified = await showEventSheet<bool>(context, (_) => _ReauthSheet(auth: auth));
    if (verified != true || !context.mounted) rethrow;
    return action();
  }
}

class _ReauthSheet extends StatefulWidget {
  const _ReauthSheet({required this.auth});
  final AccountAuth auth;

  @override
  State<_ReauthSheet> createState() => _ReauthSheetState();
}

class _ReauthSheetState extends State<_ReauthSheet> {
  final _password = TextEditingController();
  AuthErrorCode? _error;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _verify(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      if (mounted && isOnTop(context)) Navigator.of(context).pop(true);
      return;
    } on AuthException catch (e) {
      // Người dùng tự đóng cửa sổ Google/Apple: im lặng.
      if (mounted) setState(() => _error = e.code == AuthErrorCode.cancelled ? null : e.code);
    } catch (_) {
      if (mounted) setState(() => _error = AuthErrorCode.unknown);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final methods = widget.auth.reauthMethods;
    final hasPassword = methods.contains(AuthProviderKind.password);
    void withPassword() => _verify(() => widget.auth.reauthenticateWithPassword(_password.text));
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('reauth-sheet'),
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s5, AppTokens.s5, AppTokens.s5 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.reauthTitle, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.reauthText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          if (methods.isEmpty)
            Text(context.l10n.reauthAppleOtherDevice, key: const Key('reauth-apple-device'), textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tBody, h: 1.4)),
          if (hasPassword) ...[
            TextField(
              key: const Key('reauth-password'),
              controller: _password,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              onSubmitted: (_) => withPassword(),
              style: ts(t.ink, AppTokens.tBody),
              decoration: InputDecoration(hintText: context.l10n.authDelConfirmPasswordHint),
            ),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('reauth-verify'), label: context.l10n.authDelConfirmVerifyBtn, onTap: _busy ? null : withPassword),
          ],
          for (final k in methods.where((k) => k != AuthProviderKind.password)) ...[
            if (hasPassword || k != methods.first) const SizedBox(height: AppTokens.s3),
            PillButton(
              key: Key('reauth-${k.name}'),
              label: k == AuthProviderKind.google ? context.l10n.authDelConfirmVerifyGoogle : context.l10n.authDelConfirmVerifyApple,
              leading: 'shield',
              kind: BtnKind.tonal,
              onTap: _busy ? null : () => _verify(() => widget.auth.reauthenticateWithProvider(k)),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppTokens.s2),
            Semantics(liveRegion: true, child: Text(authErrorMessage(context, _error!), key: const Key('reauth-error'), textAlign: TextAlign.center, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))),
          ],
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('reauth-cancel'), label: context.l10n.wsAdminCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false)),
        ]),
      ),
    );
  }
}
