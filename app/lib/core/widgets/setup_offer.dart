import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/scoped_settings_providers.dart';
import '../router/guards.dart';
import '../../data/settings/setup_flow.dart';
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';

/// Gợi ý thiết lập lần đầu (SCR-SET-SETUP): đặt quanh khung điều hướng chính, tức chỉ có sau khi đã đăng nhập, đồng ý và chọn không gian,
/// và chỉ khi vừa đăng nhập trong lần chạy này (không phải phiên được khôi phục).
/// Hỏi đúng MỘT lần (ghi nhận ngay lúc hỏi): chọn "Thiết lập ngay" thì mở màn thiết lập, "Để sau" hay vuốt đóng thì không hỏi lại;
/// đã hoàn tất thiết lập từ trước thì không hỏi. Làm sau vẫn được ở Cài đặt › Tùy chỉnh lần đầu.
class SetupOfferHost extends ConsumerStatefulWidget {
  const SetupOfferHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SetupOfferHost> createState() => _SetupOfferHostState();
}

class _SetupOfferHostState extends ConsumerState<SetupOfferHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer());
  }

  Future<void> _offer() async {
    if (!mounted || !ref.read(sessionProvider.notifier).signedInThisRun || !shouldOfferSetup(ref.read(scopedSettingsProvider))) return;
    ref.read(scopedSettingsProvider.notifier).setupOffered();
    final router = GoRouter.of(context);
    final start = await showEventSheet<bool>(context, (_) => const _OfferSheet());
    if (start == true) router.push('/settings/setup');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _OfferSheet extends StatelessWidget {
  const _OfferSheet();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      child: Padding(
        key: const Key('setup-offer'),
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.setupOfferTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.setupOfferText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('setup-offer-start'), label: context.l10n.setupOfferStart, onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('setup-offer-later'), label: context.l10n.setupOfferLater, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop(false)),
        ]),
      ),
    );
  }
}
