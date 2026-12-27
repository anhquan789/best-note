import '../../core/widgets/late_toast.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/busy_lock.dart';
import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/logout_sheet.dart';
import '../../data/profile/profile_name.dart';
import '../../data/providers/auth_providers.dart';
import '../../data/providers/cloud_workspace_providers.dart';
import '../../data/providers/members_providers.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/members_repository.dart';
import '../../data/calendar/event_time.dart';
import '../../l10n/error_l10n.dart';
import '../../l10n/role_l10n.dart';
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-PROFILE — hồ sơ người dùng (vào từ Cài đặt). Tên đọc và ghi qua kho thành viên (cùng nguồn với thẻ hồ sơ ở Cài đặt),
/// múi giờ ghi vào `profileTzProvider` (đổi giờ hiển thị khắp app), ngôn ngữ dùng chung với Cài đặt › Ngôn ngữ (đổi là áp dụng ngay, "Hoàn tác" trả lại).
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _name = TextEditingController();
  bool _seeded = false;
  bool _busy = false;
  String _origName = '';
  late LanguageChoice _origLang = ref.read(languageChoiceProvider);
  late String _origTz = ref.read(viewerTzProvider);
  late String _tz = _origTz;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => validateProfileName(_name.text) == null;

  bool _dirty(LanguageChoice lang) => _name.text != _origName || lang != _origLang || _tz != _origTz;

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save() async {
    final gone = LateToast(context);
    final device = ref.read(deviceTzProvider);
    final tzPref = ref.read(profileTzProvider.notifier);
    setState(() => _busy = true);
    try {
      final name = _name.text.trim();
      final renamed = _name.text != _origName;
      // Đọc trước khi chờ: đổi tên có thể dựng lại các provider.
      final publish = ref.read(publishProfileNameProvider);
      if (renamed) await ref.read(membersProvider.notifier).renameMe(name);
      if (_tz != _origTz) {
        // Múi giờ của máy không nằm trong danh sách cố định: chọn nó nghĩa là theo máy.
        !profileTimeZones.contains(_tz) && _tz == device ? tzPref.followDevice() : tzPref.set(_tz);
      }
      var shared = true;
      if (renamed && publish != null) {
        try {
          await publish(name);
        } catch (_) {
          shared = false; // tên đã lưu trên máy; giữ nút Lưu để thử đẩy lại
        }
      }
      if (!mounted) return;
      setState(() {
        _name.text = name;
        if (shared) _origName = name;
        _origTz = _tz;
        _origLang = ref.read(languageChoiceProvider);
      });
      _toast(shared ? context.l10n.authProfileSaved : context.l10n.authProfileNotShared);
    } on MemberException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _undo() {
    ref.read(languageChoiceProvider.notifier).set(_origLang);
    setState(() {
      _name.text = _origName;
      _tz = _origTz;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final meId = ref.watch(meIdProvider);
    final me = ref.watch(membersProvider).asData?.value.where((m) => m.id == meId).firstOrNull;
    final account = ref.watch(currentAccountProvider);
    final lang = ref.watch(languageChoiceProvider);
    final langCode = ref.watch(localeProvider).languageCode;
    if (me != null && !_seeded) {
      _seeded = true;
      _origName = me.name;
      _name.text = me.name;
    }
    final err = _seeded ? validateProfileName(_name.text) : null;
    final errText = switch (err) {
      ProfileNameError.empty => context.l10n.authProfileNameEmpty,
      ProfileNameError.tooLong => context.l10n.authProfileNameTooLong,
      null => null,
    };
    final dirty = _dirty(lang);
    final canSave = _seeded && dirty && _valid && !_busy;
    final device = ref.watch(deviceTzProvider);
    // Chưa chọn gì thì ô múi giờ đi theo máy, kể cả khi máy vừa đọc xong hoặc vừa đổi.
    ref.listen(viewerTzProvider, (_, next) {
      if (_tz == _origTz && ref.read(profileTzProvider) == null) setState(() => _tz = _origTz = next);
    });
    final zones = [...profileTimeZones, if (device != null && !profileTimeZones.contains(device)) device];
    final fixed = {defaultViewerTz: context.l10n.authProfileTzHanoi, 'Asia/Tokyo': context.l10n.authProfileTzTokyo, 'Asia/Singapore': 'Singapore (UTC+8)', 'UTC': 'UTC'};
    String zoneName(String id) {
      final offset = offsetZoneLabel(id);
      if (offset != null) return offset;
      final z = kTimeZones.where((x) => x.id == id).firstOrNull;
      final name = z == null ? id : switch (langCode) { 'en' => z.en, 'ja' => z.ja, _ => z.vi };
      return '$name (${utcOffsetLabel(id, ref.read(clockProvider)().toUtc())})';
    }

    final tzIndex = zones.indexOf(_tz).clamp(0, zones.length - 1);
    final tzName = fixed[zones[tzIndex]] ?? zoneName(zones[tzIndex]);
    // Email của chính mình luôn lấy từ tài khoản; email trong danh sách thành viên bị xóa với người không phải quản trị (chuỗi rỗng, không phải null).
    final accountEmail = account?.email ?? '';
    final email = accountEmail.isNotEmpty ? accountEmail : (me?.email ?? '');

    Widget label(String s) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: Text(s, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)));
    Widget help(String s, {Color? color}) => Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(s, style: ts(color ?? t.ink3, AppTokens.tXs)));
    BoxDecoration field(Color bg, {Color? border}) => BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: border ?? t.line, width: AppTokens.d1p5));

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: AppTokens.touchLg,
              child: Row(children: [
                Semantics(
                  button: true,
                  label: context.l10n.authAuthBack,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.canPop() ? context.pop() : context.go('/settings'),
                    child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                  ),
                ),
                Text(context.l10n.authProfileTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6),
                children: [BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    SizedBox(
                      width: AppTokens.d96,
                      height: AppTokens.d96,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Container(
                          key: const Key('profile-avatar'),
                          width: AppTokens.d96,
                          height: AppTokens.d96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
                          child: Text(profileInitial(_name.text), style: ts(t.primaryInk, AppTokens.tAvatarLg, w: FontWeight.w800)),
                        ),
                        Positioned(
                          right: -AppTokens.s1,
                          bottom: -AppTokens.sHalf,
                          child: Container(
                            width: AppTokens.d42,
                            height: AppTokens.d42,
                            decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle, boxShadow: t.elev2),
                            child: Center(child: AppIcon.sm('camera', color: t.ink)),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(width: AppTokens.d18),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_name.text.trim().isEmpty ? '…' : _name.text.trim(), key: const Key('profile-title'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tHeading, w: FontWeight.w800, h: 1.2, ls: -0.3)),
                        const SizedBox(height: AppTokens.s2),
                        Wrap(spacing: AppTokens.s1h, runSpacing: AppTokens.s1h, children: [
                          _Badge(context.l10n.roleName(role), role == WorkspaceRole.owner ? t.warnSoft : t.surface2, role == WorkspaceRole.owner ? t.warn : t.ink2),
                          if (account != null && account.provider != AuthProviderKind.local) _Badge(account.provider == AuthProviderKind.google ? 'Google' : 'Apple', t.successSoft, t.success, icon: 'check'),
                        ]),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: AppTokens.d22),
                  label(context.l10n.authProfileName),
                  Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.d46),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                    decoration: field(t.surface, border: err == null ? null : t.danger),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      key: const Key('profile-name'),
                      controller: _name,
                      enabled: _seeded,
                      readOnly: _busy,
                      inputFormatters: [LengthLimitingTextInputFormatter(profileNameMax)],
                      style: ts(t.ink, AppTokens.tBody),
                      decoration: const InputDecoration.collapsed(hintText: ''),
                    ),
                  ),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: errText == null ? const SizedBox.shrink() : KeyedSubtree(key: const Key('profile-name-error'), child: Semantics(liveRegion: true, child: help(errText, color: t.danger)))),
                    help('${_name.text.characters.length}/$profileNameMax'),
                  ]),
                  const SizedBox(height: AppTokens.d14),
                  label('Email'),
                  Container(
                    key: const Key('profile-email'),
                    constraints: const BoxConstraints(minHeight: AppTokens.d46),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                    decoration: field(t.surface2),
                    child: Row(children: [
                      AppIcon.sm('mail', color: t.ink2),
                      const SizedBox(width: AppTokens.s3),
                      Expanded(child: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tBody))),
                      AppIcon.sm('lock', color: t.ink3),
                    ]),
                  ),
                  help(ref.watch(localAuthModeProvider)
                      ? context.l10n.authProfileEmailLocal
                      : switch (account?.provider) {
                          AuthProviderKind.apple => context.l10n.authProfileEmailApple,
                          AuthProviderKind.password => context.l10n.authProfileEmailPassword,
                          _ => context.l10n.authProfileEmailHelp,
                        }),
                  const SizedBox(height: AppTokens.d14),
                  label(context.l10n.authProfileLanguage),
                  Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.d52),
                    padding: const EdgeInsets.all(AppTokens.d3),
                    decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    // Chữ lớn: tên ngôn ngữ xuống dòng và thanh cao lên, các nút bằng nhau (không cắt chữ).
                    child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (final (code, name, choice) in [('vi', 'Tiếng Việt', LanguageChoice.vi), ('en', 'English', LanguageChoice.en), ('ja', '日本語', LanguageChoice.ja)])
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: langCode == code,
                            label: name,
                            excludeSemantics: true, onTap: () => ref.read(languageChoiceProvider.notifier).set(choice),
                            child: GestureDetector(
                              key: Key('profile-lang-$code'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => ref.read(languageChoiceProvider.notifier).set(choice),
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                                decoration: BoxDecoration(
                                  color: langCode == code ? t.surface : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppTokens.rPill),
                                  boxShadow: langCode == code ? t.elev1 : null,
                                ),
                                child: Text(name, textAlign: TextAlign.center, style: ts(langCode == code ? t.ink : t.ink2, AppTokens.tLead, w: FontWeight.w700)),
                              ),
                            ),
                          ),
                        ),
                    ])),
                  ),
                  help(context.l10n.authProfileLanguageHelp),
                  const SizedBox(height: AppTokens.d14),
                  label(context.l10n.authProfileTz),
                  Semantics(
                    button: true,
                    label: '${context.l10n.authProfileTz}: $tzName',
                    excludeSemantics: true, onTap: () => setState(() => _tz = zones[(tzIndex + 1) % zones.length]),
                    child: GestureDetector(
                      key: const Key('profile-tz'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _tz = zones[(tzIndex + 1) % zones.length]),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppTokens.d46),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                        decoration: field(t.surface),
                        child: Row(children: [
                          Expanded(child: Text(tzName, style: ts(t.ink, AppTokens.tBody), overflow: TextOverflow.ellipsis)),
                          AppIcon.sm('chevron_d', color: t.ink2),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.d28),
                  Text(context.l10n.authProfileAccountHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72)),
                  const SizedBox(height: AppTokens.s2h),
                  PillButton(label: context.l10n.authProfileLogout, kind: BtnKind.outline, onTap: () => showLogoutSheet(context)),
                  const SizedBox(height: AppTokens.s3),
                  PillButton(label: context.l10n.authDelInfoTitle, kind: BtnKind.dangerSoft, onTap: () => context.push('/delete/info')),
                ]))],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
              child: Row(children: [
                Expanded(
                  flex: 2,
                  child: KeyedSubtree(key: const Key('profile-undo'), child: PillButton(label: context.l10n.authProfileUndo, kind: BtnKind.text, height: AppTokens.d46, onTap: dirty && !_busy ? _undo : null)),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(flex: 3, child: KeyedSubtree(key: const Key('profile-save'), child: PillButton(label: context.l10n.authProfileSave, height: AppTokens.d46, onTap: canSave ? _save : null))),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.bg, this.fg, {this.icon});
  final String text;
  final Color bg, fg;
  final String? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[AppIcon.sm(icon!, color: fg), const SizedBox(width: AppTokens.s1)],
          Flexible(child: Text(text, style: ts(fg, AppTokens.tCaption, w: FontWeight.w700))),
        ]),
      );
}
