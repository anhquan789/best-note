import 'package:flutter/material.dart';
import '../../l10n/role_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/need_network_sheet.dart';
import '../../data/sync/connectivity_states.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import '../../l10n/flows_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-SYNC-NEEDNET (Gói WP-12) — "Cần mạng hay không?": danh sách thao tác chia hai nhóm (cần mạng / làm được ngay, đồng bộ sau). Chạm một dòng để xem app báo gì
/// với quyền và trạng thái mạng HIỆN TẠI: thiếu quyền thì báo về quyền trước (không báo về mạng); cần mạng mà đang ngoại tuyến thì mở bảng "Cần mạng để …".
class OfflineActionsPage extends ConsumerStatefulWidget {
  const OfflineActionsPage({super.key});

  @override
  ConsumerState<OfflineActionsPage> createState() => _OfflineActionsPageState();
}

class _OfflineActionsPageState extends ConsumerState<OfflineActionsPage> {
  String? _resultId;
  GateReason? _result;

  void _tap(OfflineAction a, WorkspaceRole role, bool offline) {
    final r = gateAction(a, role, offline: offline);
    setState(() {
      _resultId = a.id;
      _result = r;
    });
    if (r == GateReason.needsNetwork) showNeedNetworkSheet(context, verb: context.l10n.offlineActionVerb(a), onRetry: () => _tap(a, role, ref.read(offlineProvider)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    Widget row(OfflineAction a) {
      final noPerm = role.index > a.minRole.index;
      final need = a.need == NetNeed.needsNetwork;
      final res = _resultId == a.id ? _result : null;
      return Semantics(
        button: true,
        label: '${context.l10n.offlineActionLabel(a)}, ${need ? context.l10n.connectivityBadgeNeed : context.l10n.connectivityBadgeNow}${noPerm ? ', ${context.l10n.connectivityNeedRole(context.l10n.roleName(a.minRole))}' : ''}',
        excludeSemantics: true, onTap: () => _tap(a, role, offline),
        child: GestureDetector(
          key: Key('action-${a.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(a, role, offline),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            margin: const EdgeInsets.only(bottom: AppTokens.s2),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: res == null ? t.line : t.primary, width: res == null ? AppTokens.stroke : AppTokens.strokeStrong)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppIcon(a.icon, color: t.ink2),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(context.l10n.offlineActionLabel(a), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3))),
                _Badge(text: need ? context.l10n.connectivityBadgeNeed : context.l10n.connectivityBadgeNow, icon: need ? 'cloud_off' : 'check', warn: need),
              ]),
              if (noPerm) Padding(padding: const EdgeInsets.only(top: AppTokens.s1, left: AppTokens.s8), child: Row(children: [AppIcon.sm('lock', color: t.ink3), const SizedBox(width: AppTokens.s1), Expanded(child: Text(context.l10n.connectivityNeedRole(context.l10n.roleName(a.minRole)), key: Key('perm-${a.id}'), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600)))])),
              if (res != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppTokens.s2, left: AppTokens.s8),
                  child: Text(
                    switch (res) {
                      GateReason.noPermission => context.l10n.connectivityNeedRole(context.l10n.roleName(a.minRole)),
                      GateReason.needsNetwork => context.l10n.connectivityNeedTitle(context.l10n.offlineActionVerb(a)),
                      GateReason.allowed => need ? context.l10n.connectivityResultOnline : offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.connectivityResultNow, otherwise: context.l10n.connectivityResultNowLocal),
                    },
                    key: Key('result-${a.id}'),
                    style: ts(res == GateReason.allowed ? t.success : t.warn, AppTokens.tSm, w: FontWeight.w700, h: 1.35),
                  ),
                ),
            ]),
          ),
        ),
      );
    }

    Widget head(String s, {Key? key}) => Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, key: key, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.connectivityHelpTitle, children: [
        Text(context.l10n.connectivityHelpIntro, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        if (offline) ConnectivityBanner(kind: BannerKind.offline, message: context.l10n.connectivityHelpOffline, margin: EdgeInsets.zero) else Text(context.l10n.connectivityHelpOnline, key: const Key('help-online'), style: ts(t.success, AppTokens.tSm, w: FontWeight.w700)),
        head(context.l10n.connectivityNeedNet, key: const Key('group-need')),
        for (final a in offlineActions.where((a) => a.need == NetNeed.needsNetwork)) row(a),
        head(context.l10n.connectivityDoNow, key: const Key('group-now')),
        for (final a in offlineActions.where((a) => a.need == NetNeed.immediate)) row(a),
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.connectivityPermFirst, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.icon, required this.warn});
  final String text, icon;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = warn ? t.warn : t.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
      decoration: BoxDecoration(color: warn ? t.warnSoft : t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: fg), const SizedBox(width: AppTokens.s1), Text(text, style: ts(fg, AppTokens.tXs, w: FontWeight.w700))]),
    );
  }
}
