import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/privacy/remote_flags.dart';
import '../../data/providers/privacy_center_providers.dart';
import 'privacy_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/privacy_l10n.dart';

/// SCR-PRIV-KILLSWITCH (Gói WP-15) — những tính năng người vận hành đang tạm tắt từ xa, phần còn dùng bình thường, và "Kiểm tra lại".
/// Dữ liệu và thay đổi đang chờ gửi vẫn an toàn trên máy; không có công tắc nào ở phía người dùng (chỉ đọc cờ).
class FeatureOffPage extends ConsumerStatefulWidget {
  const FeatureOffPage({super.key});

  @override
  ConsumerState<FeatureOffPage> createState() => _FeatureOffPageState();
}

class _FeatureOffPageState extends ConsumerState<FeatureOffPage> {
  bool _failed = false, _busy = false;

  Future<void> _recheck() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref.read(remoteFlagsProvider.notifier).refresh();
    if (mounted) {
      setState(() {
        _busy = false;
        _failed = !ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final v = killSwitchView(ref.watch(remoteFlagsProvider));
    final offline = ref.watch(offlineProvider);
    Widget list(Key key, List<String> ids, String icon, Color color) =>
        KeyedSubtree(
          key: key,
          child: PrivacyCard(
            children: [
              for (final id in ids)
                _Item(
                  name: context.l10n.privacyFeatureNameText(id),
                  icon: icon,
                  color: color,
                ),
            ],
          ),
        );
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.privacyFeaturesTitle,
        backLabel: context.l10n.privacyBack,
        fallbackRoute: '/settings/privacy',
        children: [
          KeyedSubtree(
            key: const Key('features-page'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    v.anyOff ? context.l10n.privacySomeOff : context.l10n.privacyAllOn,
                    style: ts(
                      t.ink,
                      AppTokens.tTitle,
                      w: FontWeight.w800,
                      h: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s2),
                Text(
                  v.anyOff ? context.l10n.privacyOffText : context.l10n.privacyAllOnText,
                  style: ts(t.ink2, AppTokens.tBody, h: 1.5),
                ),
                if (v.anyOff) ...[
                  const SizedBox(height: AppTokens.s4),
                  list(const Key('features-off-list'), v.off, 'alert', t.warn),
                  if (v.off.contains('sync')) ...[
                    const SizedBox(height: AppTokens.s3),
                    NoteBox(
                      tone: NoteTone.info,
                      icon: 'shield',
                      text: context.l10n.privacySyncSafe,
                    ),
                  ],
                ],
                PrivacyHead(context.l10n.privacyWorking),
                list(
                  const Key('features-working-list'),
                  v.working,
                  'check',
                  t.success,
                ),
                const SizedBox(height: AppTokens.s5),
                if (offline)
                  Padding(
                    padding: EdgeInsets.only(bottom: AppTokens.s3),
                    child: NoteBox(
                      tone: NoteTone.warn,
                      icon: 'cloud_off',
                      text: context.l10n.privacyNeedNet,
                    ),
                  ),
                if (_failed && !offline)
                  Padding(
                    padding: EdgeInsets.only(bottom: AppTokens.s3),
                    child: NoteBox(
                      tone: NoteTone.danger,
                      icon: 'alert',
                      text: context.l10n.privacyCheckFailed,
                    ),
                  ),
                KeyedSubtree(
                  key: const Key('features-recheck'),
                  child: PillButton(
                    label: context.l10n.privacyRecheck,
                    leading: 'refresh',
                    onTap: offline || _busy ? null : _recheck,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.name, required this.icon, required this.color});
  final String name, icon;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      PrivacyBullets(items: [name], icon: icon, color: color);
}
