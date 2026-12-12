import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/text_fold.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/logout_sheet.dart';
import 'settings_catalog.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-HOME — Cài đặt: tìm kiếm, cài đặt nhanh (Tối, Chữ lớn, Gói, Xuất dữ liệu), trạng thái đồng bộ, 9 nhóm có thể mở rộng
/// (ẩn theo vai trò và theo đăng nhập), Đăng xuất / Xóa tài khoản. Mục chưa có màn báo "sẽ có ở bước sau".
/// TODO(M5): các màn con còn lại, nhớ nhóm đang mở, bố cục hai cột trên máy tính bảng, "Chờ G1" của gói.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _search = TextEditingController();
  final _open = <String>{'account'};

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _go(SettingsItem it) {
    if (it.route.isNotEmpty) {
      context.push(it.route);
    } else {
      _toast(context.l10n.settingsSoon);
    }
  }

  String? _value(SettingsItem it) {
    switch (it.id) {
      case 'lang':
        return switch (ref.watch(languageChoiceProvider)) {
          LanguageChoice.system => context.l10n.settingsThemeSystem,
          LanguageChoice.vi => 'Tiếng Việt',
          LanguageChoice.en => 'English',
          LanguageChoice.ja => '日本語',
        };
      case 'theme':
        return switch (ref.watch(themeModeProvider)) {
          ThemeMode.system => context.l10n.settingsThemeSystem,
          ThemeMode.light => context.l10n.settingsThemeLight,
          ThemeMode.dark => context.l10n.settingsThemeDark,
        };
      case 'about':
        return context.l10n.settingsVersion;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final signedIn = ref.watch(sessionProvider).signedIn;
    final offline = ref.watch(offlineProvider);
    final themeMode = ref.watch(themeModeProvider);
    final dark = themeMode == ThemeMode.dark || (themeMode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final large = (ref.watch(textScaleProvider) ?? 0) >= 130;
    final query = foldText(_search.text.trim()).text;

    final groups = [
      for (final g in settingsGroups)
        if (!(g.needsAuth && !signedIn)) (g, [for (final i in g.items) if (i.visibleTo(role, signedIn: signedIn)) i]),
    ].where((e) => e.$2.isNotEmpty).toList();

    final results = query.isEmpty
        ? const <(SettingsGroup, SettingsItem)>[]
        : [
            for (final (g, items) in groups)
              for (final i in items)
                if (foldText('${l.settingsItemTitle(i)} ${l.settingsItemDesc(i) ?? ''} ${i.keywords} ${l.settingsGroupTitle(g)}').text.contains(query)) (g, i),
          ];

    Widget chip(String label, String icon, VoidCallback onTap, {bool on = false}) => Semantics(
          button: true,
          toggled: on ? true : null,
          label: label,
          onTap: onTap,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary) : null),
              child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: on ? t.primary : t.ink2), const SizedBox(width: AppTokens.s1h), Flexible(child: Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600)))]),
            ),
          ),
        );

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s2, 0),
            alignment: Alignment.centerLeft,
            child: Semantics(header: true, child: Text(context.l10n.settingsTitle, style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.2))),
          ),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s1), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.settingsOfflineBanner)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
              children: [
                if (!signedIn)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.s3),
                    child: Container(
                      padding: const EdgeInsets.all(AppTokens.s4),
                      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(context.l10n.settingsSignedOutTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                        const SizedBox(height: AppTokens.s1),
                        Text(context.l10n.settingsSignedOutText, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
                        const SizedBox(height: AppTokens.s3),
                        PillButton(label: context.l10n.settingsSignIn, expand: false, onTap: () => context.go('/login')),
                      ]),
                    ),
                  ),
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: t.line, width: 1.5)),
                  child: Row(children: [
                    AppIcon.sm('search', color: t.ink3),
                    const SizedBox(width: AppTokens.s2),
                    Expanded(child: TextField(controller: _search, textInputAction: TextInputAction.search, style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: context.l10n.settingsSearchHint, hintStyle: ts(t.ink3, AppTokens.tBody)))),
                    if (_search.text.isNotEmpty)
                      Semantics(button: true, label: context.l10n.settingsClearSearch, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _search.clear, child: SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin, child: Center(child: AppIcon.sm('x', color: t.ink2))))),
                  ]),
                ),
                if (query.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s3),
                  if (results.isEmpty)
                    StateBlock(
                      art: const ToneArt(icon: 'search', tone: NoteTone.neutral, size: 88),
                      title: context.l10n.settingsNoResultTitle,
                      text: context.l10n.settingsNoResultText,
                      actions: [
                        PillButton(label: context.l10n.settingsClearSearch, kind: BtnKind.tonal, expand: false, onTap: _search.clear),
                        PillButton(label: context.l10n.settingsOpenHelp, kind: BtnKind.text, expand: false, onTap: () => _toast(context.l10n.settingsSoon)),
                      ],
                    )
                  else
                    _Card(children: [for (final (g, i) in results) _ItemRow(item: i, value: _value(i), path: l.settingsGroupTitle(g), onTap: () => _go(i))]),
                ] else ...[
                  const SizedBox(height: AppTokens.s4),
                  Semantics(header: true, child: Text(context.l10n.settingsQuick, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
                  const SizedBox(height: AppTokens.s2),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    chip(context.l10n.settingsQuickDark, 'moon', () => ref.read(themeModeProvider.notifier).set(dark ? ThemeMode.light : ThemeMode.dark), on: dark),
                    if (signedIn) chip(context.l10n.settingsQuickLargeText, 'info', () => large ? ref.read(textScaleProvider.notifier).useSystem() : ref.read(textScaleProvider.notifier).set(130), on: large),
                    if (signedIn) chip(context.l10n.settingsQuickPlan, 'star', () => _toast(context.l10n.settingsSoon)),
                    if (signedIn && role == WorkspaceRole.owner) chip(context.l10n.settingsQuickExport, 'download', () => _toast(context.l10n.settingsSoon)),
                  ]),
                  if (signedIn) ...[
                    const SizedBox(height: AppTokens.s4),
                    Semantics(
                      button: true,
                      label: '${context.l10n.settingsSyncTitle}: ${offline ? context.l10n.settingsSyncOffline : context.l10n.settingsSynced}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _toast(context.l10n.settingsSoon),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 56),
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                          decoration: BoxDecoration(color: offline ? t.warnSoft : t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                          child: Row(children: [
                            AppIcon(offline ? 'cloud_off' : 'cloud_sync', color: offline ? t.warn : t.success),
                            const SizedBox(width: AppTokens.s3),
                            Expanded(child: Text(context.l10n.settingsSyncTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                            Text(offline ? context.l10n.settingsSyncOffline : context.l10n.settingsSynced, style: ts(offline ? t.warn : t.success, AppTokens.tSm, w: FontWeight.w700)),
                          ]),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.s4),
                  Semantics(header: true, child: Text(context.l10n.settingsAllSettings, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
                  const SizedBox(height: AppTokens.s2),
                  for (final (g, items) in groups) ...[
                    _GroupCard(
                      group: g,
                      items: items,
                      open: _open.contains(g.id),
                      onToggle: () => setState(() => _open.contains(g.id) ? _open.remove(g.id) : _open.add(g.id)),
                      valueOf: _value,
                      onItem: _go,
                    ),
                    const SizedBox(height: AppTokens.s2),
                  ],
                  if (signedIn) ...[
                    const SizedBox(height: AppTokens.s2),
                    Semantics(header: true, child: Text(context.l10n.settingsYourAccount, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
                    const SizedBox(height: AppTokens.s2),
                    _Card(children: [
                      _ItemRow(item: SettingsItem(id: 'signout', icon: 'logout', danger: true), title: context.l10n.settingsSignOut, onTap: () => showLogoutSheet(context)),
                      _ItemRow(item: SettingsItem(id: 'delete-account', icon: 'trash', danger: true), title: context.l10n.settingsDeleteAccount, onTap: () => context.push('/delete/info')),
                    ]),
                  ],
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, thickness: 1, color: t.line), children[i]],
        ]),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.items, required this.open, required this.onToggle, required this.valueOf, required this.onItem});
  final SettingsGroup group;
  final List<SettingsItem> items;
  final bool open;
  final VoidCallback onToggle;
  final String? Function(SettingsItem) valueOf;
  final ValueChanged<SettingsItem> onItem;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final color = palette[group.colorIndex % palette.length];
    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
            button: true,
            expanded: open,
            label: '${context.l10n.settingsGroupTitle(group)}. ${context.l10n.settingsGroupDesc(group)}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2h),
                child: Row(children: [
                  Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: Color.alphaBlend(color.withValues(alpha: .18), t.surface), borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(group.icon, color: color)),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(context.l10n.settingsGroupTitle(group), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                      Text(context.l10n.settingsGroupDesc(group), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
                    ]),
                  ),
                  const SizedBox(width: AppTokens.s2),
                  RotatedBox(quarterTurns: open ? 2 : 0, child: AppIcon.sm('chevron_d', color: t.ink3)),
                ]),
              ),
            ),
          ),
          if (open) ...[
            for (final i in items) ...[Divider(height: 1, thickness: 1, color: t.line), _ItemRow(item: i, value: valueOf(i), onTap: () => onItem(i))],
          ],
        ]),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.onTap, this.value, this.path, this.title});
  final SettingsItem item;
  final String? value, path;

  /// Tên hiển thị cho dòng không thuộc danh mục (Đăng xuất, Xóa tài khoản); dòng của danh mục lấy tên từ ARB.
  final String? title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final name = title ?? l.settingsItemTitle(item), desc = l.settingsItemDesc(item);
    final fg = item.danger ? t.danger : t.ink;
    return Semantics(
      button: true,
      label: [name, ?value, ?desc].join('. '),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          child: Row(children: [
            AppIcon(item.icon, color: item.danger ? t.danger : t.ink2),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (path != null) Text(path!, style: ts(t.ink3, AppTokens.tXs, h: 1.2)),
                Text(name, style: ts(fg, AppTokens.tBody, w: FontWeight.w600, h: 1.3)),
                if (desc != null && path == null) Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
              ]),
            ),
            if (value != null) Padding(padding: const EdgeInsets.only(left: AppTokens.s2), child: Text(value!, style: ts(t.ink2, AppTokens.tSm))),
            const SizedBox(width: AppTokens.s1),
            AppIcon.sm('chevron_r', color: t.ink3),
          ]),
        ),
      ),
    );
  }
}
