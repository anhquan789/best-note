import 'package:flutter/material.dart';

import 'app_widgets.dart';
import 'state_block.dart';
import '../../l10n/l10n.dart';

/// SCR-SYNC-OFFLINE — phần dữ liệu CHƯA từng tải về máy khi đang ngoại tuyến: nói rõ "chưa có dữ liệu, cần mạng" và trang trống không có nghĩa là không có gì
/// (khác với danh sách rỗng thật). [onRetry] chạy khi người dùng bấm "Thử khi có mạng".
class OfflineNoData extends StatelessWidget {
  const OfflineNoData({super.key, this.onRetry});
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => StateBlock(
        key: const Key('offline-no-data'),
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: context.l10n.connectivityNoDataTitle,
        text: context.l10n.connectivityNoDataText,
        actions: [if (onRetry != null) PillButton(key: const Key('offline-no-data-retry'), label: context.l10n.connectivityNoDataAction, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: onRetry)],
      );
}
