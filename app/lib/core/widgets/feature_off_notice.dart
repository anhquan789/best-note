import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/privacy_center_providers.dart';
import '../state/app_state.dart';
import 'app_widgets.dart';
import 'state_block.dart';
import '../../l10n/l10n.dart';

/// Thông báo "tính năng tạm thời tắt" (công tắc từ xa). Dùng thay nội dung của màn thuộc tính năng đó; không sập, không mất dữ liệu.
/// [extra] là nút thêm của màn đó (ví dụ "Ngắt kết nối" để vẫn xóa được dữ liệu).
class FeatureOffNotice extends ConsumerStatefulWidget {
  const FeatureOffNotice({
    super.key,
    required this.featureName,
    this.extra = const [],
  });
  final String featureName;
  final List<Widget> extra;

  @override
  ConsumerState<FeatureOffNotice> createState() => _FeatureOffNoticeState();
}

class _FeatureOffNoticeState extends ConsumerState<FeatureOffNotice> {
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
    final offline = ref.watch(offlineProvider);
    return StateBlock(
      key: const Key('feature-off'),
      art: const ToneArt(icon: 'info', tone: NoteTone.warn),
      title: context.l10n.featureOffTitle(widget.featureName),
      text: context.l10n.featureOffText,
      actions: [
        if (offline)
          NoteBox(
            tone: NoteTone.warn,
            icon: 'cloud_off',
            text: context.l10n.featureOffNeedNet,
          ),
        if (_failed && !offline)
          NoteBox(
            tone: NoteTone.danger,
            icon: 'alert',
            text: context.l10n.featureOffFailed,
          ),
        KeyedSubtree(
          key: const Key('feature-off-recheck'),
          child: PillButton(
            label: context.l10n.featureOffRecheck,
            leading: 'refresh',
            onTap: offline || _busy ? null : _recheck,
          ),
        ),
        KeyedSubtree(
          key: const Key('feature-off-details'),
          child: PillButton(
            label: context.l10n.featureOffDetails,
            kind: BtnKind.tonal,
            onTap: () => context.push('/settings/privacy/features'),
          ),
        ),
        ...widget.extra,
      ],
    );
  }
}
