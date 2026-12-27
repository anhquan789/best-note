import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/late_toast.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/firebase/doc_store.dart' show DocPermissionDenied;
import '../../../data/providers/account_deletion_providers.dart';
import '../../../data/providers/auth_providers.dart' show authRepositoryProvider;
import '../../../data/repositories/workspace_admin_repository.dart';
import '../../../l10n/admin_l10n.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/email_auth_form.dart' show authErrorMessage;
import 'delete_widgets.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/state/haptics.dart';
import '../../../data/errors/err_code.dart';
import '../../../l10n/error_l10n.dart';

/// SCR-AUTH-DELETE-CONFIRM — 1) đăng nhập lại để xác minh, 2) giữ nút 2 giây (hoặc gõ "XÓA").
/// Tài khoản Firebase thật: xác minh bằng mật khẩu (reauthenticate) rồi xóa dữ liệu đám mây ở máy khách và tài khoản đăng nhập (Q163,
/// `AccountDeleter`). Phiên cục bộ/bản giả (chưa có đám mây): giữ luồng cũ, không có gì để xóa ở máy chủ.
class DeleteConfirmPage extends ConsumerStatefulWidget {
  const DeleteConfirmPage({super.key});

  @override
  ConsumerState<DeleteConfirmPage> createState() => _DeleteConfirmPageState();
}

class _DeleteConfirmPageState extends ConsumerState<DeleteConfirmPage> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: AppMotion.holdToConfirm)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        ProviderScope.containerOf(context).read(hapticsProvider).warning();
        _finish();
      }
    });
  final _typed = TextEditingController();
  final _password = TextEditingController();
  bool _verified = false;
  bool _typing = false;
  bool _busy = false;
  AuthErrorCode? _authError;
  bool? _cloudNetworkError; // true: mất mạng giữa chừng; false: máy chủ từ chối (Rules)
  WorkspaceAdminError? _sharedError; // không rời được không gian chung (chưa xóa gì)

  @override
  void initState() {
    super.initState();
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _hold.dispose();
    _typed.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _real => ref.read(accountDeleterProvider) != null;

  /// Cách xác minh theo tài khoản (mật khẩu, Google, hoặc chỉ Apple); mặc định mật khẩu.
  List<AuthProviderKind> get _methods => ref.read(accountAuthProvider)?.reauthMethods ?? const [AuthProviderKind.password];

  Future<void> _verify() async {
    final auth = ref.read(accountAuthProvider);
    if (auth == null || _busy) return;
    setState(() {
      _busy = true;
      _authError = null;
    });
    try {
      await auth.reauthenticateWithPassword(_password.text);
      _password.clear();
      if (mounted) setState(() => _verified = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _authError = e.code);
    } catch (_) {
      if (mounted) setState(() => _authError = AuthErrorCode.unknown);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyWith(AuthProviderKind kind) async {
    final auth = ref.read(accountAuthProvider);
    if (auth == null || _busy) return;
    setState(() {
      _busy = true;
      _authError = null;
    });
    try {
      await auth.reauthenticateWithProvider(kind);
      if (mounted) setState(() => _verified = true);
    } on AuthException catch (e) {
      // Người dùng tự hủy: im lặng, chưa xóa gì.
      if (mounted) setState(() => _authError = e.code == AuthErrorCode.cancelled ? null : e.code);
    } catch (_) {
      if (mounted) setState(() => _authError = AuthErrorCode.unknown);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    final deleter = ref.read(accountDeleterProvider);
    if (deleter == null) {
      if (mounted) context.go('/delete/done');
      return;
    }
    if (_busy) return;
    final gone = LateToast(context);
    final router = GoRouter.of(context); // phiên mất ngay khi tài khoản bị xóa nên trang này có thể đã bị đóng khi xong
    setState(() {
      _busy = true;
      _cloudNetworkError = null;
      _authError = null;
      _sharedError = null;
    });
    try {
      await deleter.run();
      router.go('/delete/done?cloud=1');
      return;
    } on WorkspaceAdminException catch (e) {
      if (!mounted) return gone.show(gone.l10n.wsAdminErrorText(e.error));
      if (mounted) {
        setState(() {
          if (e.error == WorkspaceAdminError.needsNetwork) {
            _cloudNetworkError = true;
          } else {
            _sharedError = e.error;
            if (e.error == WorkspaceAdminError.recentLoginRequired) _verified = false;
          }
        });
      }
    } on DocPermissionDenied {
      if (!mounted) return gone.show(gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _cloudNetworkError = false);
    } on AuthException catch (e) {
      // Cần đăng nhập lại gần đây: đám mây đã xóa xong, chỉ còn tài khoản; xác minh lại rồi thử tiếp.
      if (!mounted) return gone.show(gone.l10n.errMsg(ErrCode.actionFailed.msg));
      if (mounted) {
        setState(() {
          _authError = e.code;
          if (e.code == AuthErrorCode.sessionExpired) _verified = false;
        });
      }
    } catch (_) {
      if (!mounted) return gone.show(gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _cloudNetworkError = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final impact = ref.watch(accountDeletionImpactProvider).asData?.value;
    return DeleteScaffold(
      title: context.l10n.authDelConfirmTitle,
      bottom: PillButton(label: context.l10n.authDelConfirmCancel, kind: BtnKind.tonal, onTap: () => context.go('/settings/profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          // Bản dùng thử (chưa nối Firebase) không xóa gì thật: nói rõ ngay từ đầu (Q355).
          if (ref.watch(accountDeleterProvider) == null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(key: const Key('del-trial-banner'), tone: NoteTone.warn, icon: 'info', text: context.l10n.authDelTrialBefore),
            ),
          _Stepper(verified: _verified),
          const SizedBox(height: AppTokens.d14),
          if (impact != null && impact.blocking.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(key: const Key('del-shared-blocked'), tone: NoteTone.danger, icon: 'alert', text: context.l10n.authDelSharedBlocked(impact.blocking.join(', '))),
            ),
          if (impact != null && impact.pending.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(key: const Key('del-shared-pending'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.authDelSharedPending(impact.pending.join(', '))),
            ),
          if (_sharedError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(key: const Key('del-shared-error'), tone: NoteTone.danger, icon: 'alert', text: context.l10n.wsAdminErrorText(_sharedError!)),
            ),
          Container(
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d20), border: Border.all(color: t.line)),
            child: Column(children: [
              Row(children: [
                Container(
                  width: AppTokens.s10,
                  height: AppTokens.s10,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _verified ? t.success : t.surface3, shape: BoxShape.circle),
                  child: _verified ? AppIcon('check', color: t.onColor) : AppIcon.sm('shield', color: t.ink2),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_verified ? context.l10n.authDelConfirmVerified : context.l10n.authDelConfirmVerify, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
                    if ((ref.read(authRepositoryProvider).currentUser?.email ?? '').isNotEmpty) Text(ref.read(authRepositoryProvider).currentUser!.email, style: ts(t.ink3, AppTokens.tSm)),
                  ]),
                ),
              ]),
              if (!_verified && !_real) ...[
                const SizedBox(height: AppTokens.s3),
                ReauthGoogleButton(onTap: () => setState(() => _verified = true)),
              ],
              if (!_verified && _real) ...[
                const SizedBox(height: AppTokens.s3),
                if (_methods.isEmpty)
                  NoteBox(key: const Key('del-apple-device'), tone: NoteTone.warn, icon: 'info', text: context.l10n.authDelAppleOtherDevice)
                else if (ref.read(accountAuthProvider)?.appleAccessRemovedByHand ?? false) ...[
                  NoteBox(key: const Key('del-apple-hand'), tone: NoteTone.info, icon: 'info', text: context.l10n.authDelAppleByHand),
                  const SizedBox(height: AppTokens.s3),
                ],
                if (_methods.contains(AuthProviderKind.password)) ...[
                  Container(
                    key: const Key('del-password'),
                    height: AppTokens.touch,
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d14), border: Border.all(color: t.line, width: 1.5)),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _password,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      style: ts(t.ink, AppTokens.tBody),
                      decoration: InputDecoration.collapsed(hintText: context.l10n.authDelConfirmPasswordHint),
                    ),
                  ),
                  const SizedBox(height: AppTokens.s3),
                  PillButton(label: context.l10n.authDelConfirmVerifyBtn, onTap: _busy ? null : _verify),
                ],
                for (final k in _methods.where((k) => k == AuthProviderKind.google || k == AuthProviderKind.apple)) ...[
                  if (k != _methods.first || _methods.contains(AuthProviderKind.password)) const SizedBox(height: AppTokens.s3),
                  PillButton(
                    key: Key('del-reauth-${k.name}'),
                    label: k == AuthProviderKind.google ? context.l10n.authDelConfirmVerifyGoogle : context.l10n.authDelConfirmVerifyApple,
                    leading: 'shield',
                    kind: BtnKind.tonal,
                    onTap: _busy ? null : () => _verifyWith(k),
                  ),
                ],
                if (_authError != null) ...[
                  const SizedBox(height: AppTokens.s2),
                  Text(authErrorMessage(context, _authError!), key: const Key('del-auth-error'), style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700)),
                ],
              ],
            ]),
          ),
          const SizedBox(height: AppTokens.d30),
          Opacity(
            opacity: _verified ? 1 : .4,
            child: Column(children: [
              _HoldButton(controller: _hold, enabled: _verified && !_busy),
              const SizedBox(height: AppTokens.d18),
              Text(context.l10n.authDelConfirmHoldTitle, style: ts(_verified ? t.ink : t.ink2, AppTokens.tH, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(context.l10n.authDelConfirmHoldHint, style: ts(t.ink3, AppTokens.tXs)),
              const SizedBox(height: AppTokens.d14),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _verified ? () => setState(() => _typing = !_typing) : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                  child: Center(child: Text(context.l10n.authDelConfirmTypeInstead, style: ts(t.primary, AppTokens.tLead, w: FontWeight.w700))),
                ),
              ),
            ]),
          ),
          if (_verified && _typing) ...[
            const SizedBox(height: AppTokens.s3),
            Text(context.l10n.authDelConfirmTypePrompt, style: ts(t.ink, AppTokens.tLead, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s2),
            Container(
              height: AppTokens.touch,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d14), border: Border.all(color: t.line, width: 1.5)),
              alignment: Alignment.centerLeft,
              child: TextField(controller: _typed, textCapitalization: TextCapitalization.characters, style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: '')),
            ),
            const SizedBox(height: AppTokens.s3),
            PillButton(label: context.l10n.authDelConfirmFinal, kind: BtnKind.danger, onTap: !_busy && _typed.text.trim().toUpperCase() == context.l10n.authDelConfirmWord ? _finish : null),
          ],
          if (_verified && _authError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.s3),
              child: Text(authErrorMessage(context, _authError!), key: const Key('del-final-error'), style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700)),
            ),
          if (_busy && _verified) ...[
            const SizedBox(height: AppTokens.s4),
            Row(key: const Key('del-running'), mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(width: AppTokens.s5, height: AppTokens.s5, child: CircularProgressIndicator(strokeWidth: 2.5, color: t.danger)),
              const SizedBox(width: AppTokens.s3),
              Flexible(child: Text(context.l10n.authDelRunning, style: ts(t.ink2, AppTokens.tSm))),
            ]),
          ],
          if (_cloudNetworkError != null) ...[
            const SizedBox(height: AppTokens.s4),
            Text(_cloudNetworkError! ? context.l10n.authDelErrCloudNetwork : context.l10n.authDelErrCloudPermission, key: const Key('del-cloud-error'), style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700)),
            if (_cloudNetworkError!) ...[
              const SizedBox(height: AppTokens.s3),
              PillButton(label: context.l10n.authDelRetry, kind: BtnKind.tonal, onTap: _busy ? null : _finish),
            ],
          ],
        ],
      ),
    );
  }
}

class ReauthGoogleButton extends StatelessWidget {
  const ReauthGoogleButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.authDelConfirmReauth,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(AppTokens.rLg),
            border: Border.all(color: t.line, width: 1.5),
            boxShadow: t.elev1,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            ProviderButton.mark(),
            const SizedBox(width: AppTokens.s3),
            Flexible(child: Text(context.l10n.authDelConfirmReauth, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
          ]),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.verified});
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget dot(String n, bool done, bool active) => Container(
          width: AppTokens.d28,
          height: AppTokens.d28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: done ? t.success : t.surface3, shape: BoxShape.circle),
          child: done ? AppIcon('check', size: 16, color: t.onColor) : Text(n, style: ts(active ? t.ink : t.ink3, AppTokens.tCaption, w: FontWeight.w800)),
        );
    return Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: AppTokens.s2, children: [
      dot('1', verified, !verified),
      const SizedBox(width: AppTokens.s2),
      Text(context.l10n.authDelStepVerify, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w800)),
      const SizedBox(width: AppTokens.s3),
      SizedBox(width: AppTokens.touchLg, child: Divider(color: t.line, thickness: 1.5, height: 1)),
      const SizedBox(width: AppTokens.s3),
      dot('2', false, verified),
      const SizedBox(width: AppTokens.s2),
      Text(context.l10n.authDelStepHold, style: ts(verified ? t.ink : t.ink3, AppTokens.tSm, w: FontWeight.w800)),
    ]);
  }
}

/// Nút giữ 2 giây: vòng tiến độ bao quanh hình tròn đỏ nhạt có biểu tượng thùng rác.
class _HoldButton extends StatelessWidget {
  const _HoldButton({required this.controller, required this.enabled});
  final AnimationController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.authDelHoldLabel,
      child: GestureDetector(
        onTapDown: enabled ? (_) => controller.forward() : null,
        onTapUp: enabled ? (_) => controller.reverse() : null,
        onTapCancel: enabled ? () => controller.reverse() : null,
        child: AnimatedBuilder(
          animation: controller,
          builder: (_, _) => SizedBox(
            width: AppTokens.d124,
            height: AppTokens.d124,
            child: Stack(alignment: Alignment.center, children: [
              Container(width: AppTokens.d124, height: AppTokens.d124, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.surface3, width: 8))),
              SizedBox(
                width: AppTokens.d116,
                height: AppTokens.d116,
                child: CircularProgressIndicator(value: controller.value, strokeWidth: 8, color: t.danger, backgroundColor: Colors.transparent),
              ),
              Container(
                width: AppTokens.d100,
                height: AppTokens.d100,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.dangerSoft, shape: BoxShape.circle),
                child: AppIcon('trash', size: 30, color: t.danger),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
