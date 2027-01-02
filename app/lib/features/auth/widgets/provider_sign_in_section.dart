import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/auth/provider_sign_in.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_widgets.dart';
import 'email_auth_form.dart' show authErrorMessage;

/// Google và Apple dưới biểu mẫu email (dev/staging, Firebase Auth). Nhà cung cấp chưa khả dụng: nút vô hiệu kèm lý do, không có đường giả.
class ProviderSignInSection extends ConsumerStatefulWidget {
  const ProviderSignInSection({super.key, required this.onDone, this.withDivider = true});
  final VoidCallback onDone;

  /// Dòng "hoặc" phía trên: có khi nằm dưới biểu mẫu email, không khi đứng một mình.
  final bool withDivider;

  @override
  ConsumerState<ProviderSignInSection> createState() => _ProviderSignInSectionState();
}

class _ProviderSignInSectionState extends ConsumerState<ProviderSignInSection> {
  AuthErrorCode? get _error {
    final f = ref.read(loginFailureProvider);
    return f != null && !f.fromEmail ? f.code : null;
  }

  set _error(AuthErrorCode? v) => v == null ? ref.read(loginFailureProvider.notifier).clear() : ref.read(loginFailureProvider.notifier).show(false, v);

  Future<void> _signIn(AuthProviderKind kind) async {
    setState(() => _error = null);
    final ok = await ref.read(authControllerProvider.notifier).signInWith(kind);
    if (!mounted) return;
    if (ok) return widget.onDone();
    setState(() => _error = ref.read(authControllerProvider).error); // null khi người dùng tự hủy
  }

  String? _reason(BuildContext context, ProviderAvailability a) => switch (a.unavailableReason) {
        null => null,
        ProviderUnavailableReason.notBuilt => context.l10n.authProviderUnavailableNotBuilt,
        ProviderUnavailableReason.notConfigured => context.l10n.authProviderUnavailableNotConfigured,
        ProviderUnavailableReason.platformUnsupported => context.l10n.authProviderUnavailablePlatform,
      };

  @override
  Widget build(BuildContext context) {
    ref.watch(loginFailureProvider);
    final t = context.tokens;
    final busy = ref.watch(authControllerProvider).busy;
    Widget button(AuthProviderKind kind) {
      final a = ref.watch(providerAvailabilityProvider(kind));
      final google = kind == AuthProviderKind.google;
      final id = google ? 'google' : 'apple';
      return ProviderButton(
        key: Key('login-$id'),
        google: google,
        reason: _reason(context, a),
        reasonKey: Key('login-$id-reason'),
        onTap: busy || !a.isAvailable ? null : () => _signIn(kind),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.withDivider) ...[
        const SizedBox(height: AppTokens.s4),
        Row(children: [
          Expanded(child: Divider(height: 1, thickness: 1, color: t.line)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3), child: Text(context.l10n.authLoginOr, style: ts(t.ink3, AppTokens.tSm))),
          Expanded(child: Divider(height: 1, thickness: 1, color: t.line)),
        ]),
        const SizedBox(height: AppTokens.s4),
      ],
      button(AuthProviderKind.google),
      const SizedBox(height: AppTokens.s3),
      button(AuthProviderKind.apple),
      if (busy) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Center(child: SizedBox(key: const Key('login-providers-busy'), width: AppTokens.s5, height: AppTokens.s5, child: CircularProgressIndicator(strokeWidth: 2, color: t.primary)))),
      if (_error != null) ...[
        const SizedBox(height: AppTokens.s3),
        Semantics(liveRegion: true, child: Text(authErrorMessage(context, _error!), key: const Key('login-provider-error'), textAlign: TextAlign.center, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))),
      ],
    ]);
  }
}
