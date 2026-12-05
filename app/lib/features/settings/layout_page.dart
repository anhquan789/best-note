import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/layout_class.dart';
import 'settings_more_strings.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-LAYOUT (Gói WP-15) — bố cục theo bề rộng cửa sổ (Compact/Medium/Expanded), xoay màn hình không mất việc đang làm,
/// và chọn 3 hay 4 mục thanh điều hướng (áp dụng thật cho thanh dưới/thanh bên).
class LayoutPage extends ConsumerStatefulWidget {
  const LayoutPage({super.key});

  @override
  ConsumerState<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends ConsumerState<LayoutPage> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _dialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('layout-demo-dialog-open'),
        title: const Text(SettingsMoreStrings.demoDialogTitle),
        content: const Text(SettingsMoreStrings.demoDialogText),
        actions: [
          TextButton(
            key: const Key('layout-demo-dialog-close'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(SettingsMoreStrings.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final width = MediaQuery.sizeOf(context).width;
    final cls = layoutClassFor(width);
    final nav = ref.watch(navItemCountProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: SettingsMoreStrings.layoutTitle,
        children: [
          Text(
            SettingsMoreStrings.layoutLead,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          const SmHead(SettingsMoreStrings.layoutNow),
          Container(
            key: const Key('layout-current'),
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
            ),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      SettingsMoreStrings.layoutName(cls),
                      style: ts(
                        t.primary,
                        AppTokens.tTitle,
                        w: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    SettingsMoreStrings.width(width),
                    style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const SmHead(SettingsMoreStrings.layoutSizesHead),
          SmCard(
            children: [
              for (final c in LayoutClass.values)
                Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.s4,
                    vertical: AppTokens.s3,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${SettingsMoreStrings.layoutName(c)} · ${SettingsMoreStrings.layoutRange(c)}',
                          style: ts(
                            c == cls ? t.primary : t.ink,
                            AppTokens.tBody,
                            w: c == cls ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SmHead(SettingsMoreStrings.rotateHead),
          SmCard(
            padding: const EdgeInsets.all(AppTokens.s4),
            children: [
              for (final p in SettingsMoreStrings.rotatePoints)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.s2),
                  child: Text(p, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
                ),
              const SizedBox(height: AppTokens.s2),
              TextField(
                key: const Key('layout-demo-field'),
                controller: _field,
                decoration: const InputDecoration(
                  labelText: SettingsMoreStrings.demoField,
                ),
              ),
              const SizedBox(height: AppTokens.s3),
              KeyedSubtree(
                key: const Key('layout-demo-dialog'),
                child: PillButton(
                  label: SettingsMoreStrings.demoDialog,
                  kind: BtnKind.tonal,
                  onTap: _dialog,
                ),
              ),
            ],
          ),
          const SmHead(SettingsMoreStrings.navHead),
          Text(
            SettingsMoreStrings.navLead,
            style: ts(t.ink2, AppTokens.tSm, h: 1.45),
          ),
          const SizedBox(height: AppTokens.s3),
          Wrap(
            spacing: AppTokens.s2,
            runSpacing: AppTokens.s2,
            children: [
              for (final c in navItemChoices)
                KeyedSubtree(
                  key: Key('layout-nav-$c'),
                  child: SmChoice(
                    label: SettingsMoreStrings.navChoice(c),
                    selected: nav == c,
                    onTap: () => n.setNavItems(c),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.s2),
          Text(
            SettingsMoreStrings.navHint,
            style: ts(t.ink3, AppTokens.tXs, h: 1.4),
          ),
        ],
      ),
    );
  }
}
