import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_widgets.dart';

/// Thông báo đã dịch cho một mã lỗi đăng nhập.
String authErrorMessage(BuildContext context, AuthErrorCode code) => switch (code) {
      AuthErrorCode.network => context.l10n.authLoginErrNetwork,
      AuthErrorCode.accountDeleted => context.l10n.authLoginErrDeleted,
      AuthErrorCode.sessionExpired => context.l10n.authLoginErrExpired,
      AuthErrorCode.invalidEmail => context.l10n.authLoginErrEmail,
      AuthErrorCode.wrongCredentials => context.l10n.authLoginErrWrong,
      AuthErrorCode.emailInUse => context.l10n.authLoginErrEmailInUse,
      AuthErrorCode.weakPassword => context.l10n.authLoginErrWeak,
      AuthErrorCode.tooManyRequests => context.l10n.authLoginErrTooMany,
      AuthErrorCode.accountDisabled => context.l10n.authLoginErrDisabled,
      AuthErrorCode.wrongAccount => context.l10n.authErrWrongAccount,
      AuthErrorCode.revokeFailed => context.l10n.authLoginErrRevoke,
      AuthErrorCode.notConfigured => context.l10n.authLoginErrNotConfigured,
      AuthErrorCode.accountExistsWithDifferentCredential => context.l10n.authLoginErrAccountExists,
      AuthErrorCode.cancelled || AuthErrorCode.unknown => context.l10n.authLoginErrUnknown,
    };

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
const _minPassword = 6;

/// Biểu mẫu đăng nhập/đăng ký bằng email và mật khẩu (dev/staging, khi dùng Firebase Auth). Mật khẩu chỉ nằm trong ô nhập, không lưu.
class EmailAuthForm extends ConsumerStatefulWidget {
  const EmailAuthForm({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  ConsumerState<EmailAuthForm> createState() => _EmailAuthFormState();
}

class _EmailAuthFormState extends ConsumerState<EmailAuthForm> {
  final _email = TextEditingController(), _password = TextEditingController();
  bool _signUp = false, _busy = false, _submitted = false, _resetSent = false;
  AuthErrorCode? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailOk => _emailPattern.hasMatch(_email.text.trim());
  bool get _passwordOk => _password.text.length >= _minPassword;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _submitted = true;
      _error = null;
      _resetSent = false;
    });
    if (!_emailOk || !_passwordOk) return;
    setState(() => _busy = true);
    final ctl = ref.read(authControllerProvider.notifier);
    final ok = _signUp ? await ctl.signUpWithEmail(_email.text, _password.text) : await ctl.signInWithEmail(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) return widget.onDone();
    setState(() => _error = ref.read(authControllerProvider).error);
  }

  Future<void> _forgot() async {
    if (_busy) return;
    setState(() {
      _submitted = true;
      _error = null;
      _resetSent = false;
    });
    if (!_emailOk) return;
    setState(() => _busy = true);
    final ok = await ref.read(authControllerProvider.notifier).sendPasswordReset(_email.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _resetSent = ok;
      _error = ok ? null : ref.read(authControllerProvider).error;
    });
  }

  Widget _field(AppTokens t, {required Key key, required String label, required TextEditingController c, required bool obscure, required String? error, required Key errorKey, required List<String> hints, TextInputType? type}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        key: key,
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: error == null ? t.line : t.danger, width: AppTokens.d1p5)),
        alignment: Alignment.centerLeft,
        child: Semantics(
          label: label,
          textField: true,
          child: TextField(
            controller: c,
            obscureText: obscure,
            keyboardType: type,
            autocorrect: false,
            enableSuggestions: !obscure,
            autofillHints: hints,
            textInputAction: obscure ? TextInputAction.done : TextInputAction.next,
            inputFormatters: obscure ? null : [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
            onChanged: (_) => setState(() {}),
            onSubmitted: obscure ? (_) => _submit() : null,
            style: ts(t.ink, AppTokens.tBody),
            decoration: InputDecoration.collapsed(hintText: label, hintStyle: ts(t.ink3, AppTokens.tBody)),
          ),
        ),
      ),
      if (error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(error, key: errorKey, style: ts(t.danger, AppTokens.tXs))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _field(t,
          key: const Key('login-email'),
          label: context.l10n.authLoginEmailLabel,
          c: _email,
          obscure: false,
          error: _submitted && !_emailOk ? context.l10n.authLoginErrEmail : null,
          errorKey: const Key('login-email-error'),
          hints: const [AutofillHints.email],
          type: TextInputType.emailAddress),
      const SizedBox(height: AppTokens.s3),
      _field(t,
          key: const Key('login-password'),
          label: context.l10n.authLoginPasswordLabel,
          c: _password,
          obscure: true,
          error: _submitted && !_passwordOk && !_resetSent ? context.l10n.authLoginErrPasswordShort : null,
          errorKey: const Key('login-password-error'),
          hints: [_signUp ? AutofillHints.newPassword : AutofillHints.password]),
      if (_error != null) ...[
        const SizedBox(height: AppTokens.s3),
        Semantics(liveRegion: true, child: Text(authErrorMessage(context, _error!), key: const Key('login-error'), style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))),
      ],
      if (_resetSent) ...[
        const SizedBox(height: AppTokens.s3),
        Semantics(liveRegion: true, child: Text(context.l10n.authLoginResetSent, key: const Key('login-reset-sent'), style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
      ],
      const SizedBox(height: AppTokens.s4),
      PillButton(key: const Key('login-submit'), label: _signUp ? context.l10n.authLoginSubmitUp : context.l10n.authLoginSubmitIn, leading: 'user', onTap: _busy ? null : _submit),
      const SizedBox(height: AppTokens.s2),
      _linkButton(t, const Key('login-toggle-mode'), _signUp ? context.l10n.authLoginToggleToIn : context.l10n.authLoginToggleToUp, () => setState(() {
            _signUp = !_signUp;
            _error = null;
            _submitted = false;
            _resetSent = false;
          })),
      if (!_signUp) _linkButton(t, const Key('login-forgot'), context.l10n.authLoginForgot, _forgot),
    ]);
  }

  Widget _linkButton(AppTokens t, Key key, String label, VoidCallback onTap) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            alignment: Alignment.center,
            child: Text(label, textAlign: TextAlign.center, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)),
          ),
        ),
      );
}
