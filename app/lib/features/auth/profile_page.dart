import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/logout_sheet.dart';
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-PROFILE — hồ sơ người dùng (vào từ Cài đặt).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController? _nameCtrl;
  TextEditingController get _name => _nameCtrl!;
  int _lang = 0;
  int _tz = 0;

  List<String> get _tzs => [context.l10n.authProfileTzHanoi, context.l10n.authProfileTzTokyo, 'Singapore (UTC+8)', 'UTC'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nameCtrl ??= TextEditingController(text: context.l10n.authDemoUserName)..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl?.dispose();
    super.dispose();
  }

  bool get _dirty => _name.text != context.l10n.authDemoUserName || _lang != 0 || _tz != 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget label(String s) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: Text(s, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)));
    Widget help(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(s, style: ts(t.ink3, AppTokens.tXs)));
    BoxDecoration field(Color bg) => BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line, width: 1.5));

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
                children: [
                  Row(children: [
                    SizedBox(
                      width: AppTokens.d96,
                      height: AppTokens.d96,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Container(
                          width: 96,
                          height: 96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
                          child: Text('Q', style: ts(t.primaryInk, AppTokens.tAvatarLg, w: FontWeight.w800)),
                        ),
                        Positioned(
                          right: -4,
                          bottom: -2,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: t.surface,
                              shape: BoxShape.circle,
                              boxShadow: t.elev2,
                            ),
                            child: Center(child: AppIcon.sm('camera', color: t.ink)),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(width: AppTokens.d18),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(context.l10n.authDemoUserName, style: ts(t.ink, AppTokens.tHeading, w: FontWeight.w800, h: 1.2, ls: -0.3)),
                        const SizedBox(height: AppTokens.s2),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _Badge(context.l10n.authProfileOwnerBadge, t.warnSoft, t.warn),
                          _Badge('Google', t.successSoft, t.success, icon: 'check'),
                        ]),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: AppTokens.d22),
                  label(context.l10n.authProfileName),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: field(t.surface),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _name,
                      inputFormatters: [LengthLimitingTextInputFormatter(40)],
                      style: ts(t.ink, AppTokens.tBody),
                      decoration: const InputDecoration.collapsed(hintText: ''),
                    ),
                  ),
                  Align(alignment: Alignment.centerRight, child: help('${_name.text.characters.length}/40')),
                  const SizedBox(height: AppTokens.d14),
                  label('Email'),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: field(t.surface2),
                    child: Row(children: [
                      AppIcon.sm('mail', color: t.ink2),
                      const SizedBox(width: AppTokens.s3),
                      Expanded(child: Text('quan@example.com', style: ts(t.ink2, AppTokens.tBody))),
                      AppIcon.sm('lock', color: t.ink3),
                    ]),
                  ),
                  help(context.l10n.authProfileEmailHelp),
                  const SizedBox(height: AppTokens.d14),
                  label(context.l10n.authProfileLanguage),
                  Container(
                    height: 50,
                    padding: const EdgeInsets.all(AppTokens.d3),
                    decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Row(children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _lang = i),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: i == _lang ? t.surface : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppTokens.rPill),
                                boxShadow: i == _lang ? t.elev1 : null,
                              ),
                              child: Text(['Tiếng Việt', 'English', '日本語'][i], style: ts(i == _lang ? t.ink : t.ink2, AppTokens.tLead, w: FontWeight.w700)),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  help(context.l10n.authProfileLanguageHelp),
                  const SizedBox(height: AppTokens.d14),
                  label(context.l10n.authProfileTz),
                  GestureDetector(
                    onTap: () => setState(() => _tz = (_tz + 1) % _tzs.length),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                      decoration: field(t.surface),
                      child: Row(children: [
                        Expanded(child: Text(_tzs[_tz], style: ts(t.ink, AppTokens.tBody), overflow: TextOverflow.ellipsis)),
                        AppIcon.sm('chevron_d', color: t.ink2),
                      ]),
                    ),
                  ),
                  const SizedBox(height: AppTokens.d28),
                  Text(context.l10n.authProfileAccountHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72)),
                  const SizedBox(height: AppTokens.s2h),
                  PillButton(label: context.l10n.authProfileLogout, kind: BtnKind.outline, onTap: () => showLogoutSheet(context)),
                  const SizedBox(height: AppTokens.s3),
                  PillButton(label: context.l10n.authDelInfoTitle, kind: BtnKind.dangerSoft, onTap: () => context.push('/delete/info')),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
              child: Row(children: [
                Expanded(
                  flex: 2,
                  child: PillButton(label: context.l10n.authProfileUndo, kind: BtnKind.text, height: 48, onTap: _dirty ? () => setState(() { _name.text = context.l10n.authDemoUserName; _lang = 0; _tz = 0; }) : null),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(flex: 3, child: PillButton(label: context.l10n.authProfileSave, height: 48, onTap: _dirty ? () {} : null)),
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
          Text(text, style: ts(fg, AppTokens.tCaption, w: FontWeight.w700)),
        ]),
      );
}
