import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/share_link_providers.dart';
import '../../data/providers/share_providers.dart';
import '../../data/share/share_links.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'link_preview.dart';
import 'link_share_strings.dart';
import 'sheet_parts.dart';

/// SCR-SHARE-EVENT — chia sẻ sự kiện bằng liên kết mở đúng lần họp ([occurrenceUtc] khi là sự kiện lặp). Liên kết chỉ mang mã ngẫu nhiên,
/// KHÔNG chứa tiêu đề/giờ/địa điểm; người nhận phải đăng nhập và là thành viên. Cần mạng; chưa có cổng (release, chưa có tên miền) thì báo chưa khả dụng.
Future<void> showShareEventSheet(BuildContext context, {required String eventId, required String eventTitle, DateTime? occurrenceUtc, bool recurring = false}) =>
    showEventSheet<void>(context, (_) => ShareEventBody(eventId: eventId, eventTitle: eventTitle, occurrenceUtc: occurrenceUtc, recurring: recurring));

class ShareEventBody extends ConsumerStatefulWidget {
  const ShareEventBody({super.key, required this.eventId, required this.eventTitle, this.occurrenceUtc, this.recurring = false});
  final String eventId, eventTitle;
  final DateTime? occurrenceUtc;
  final bool recurring;

  @override
  ConsumerState<ShareEventBody> createState() => _ShareEventBodyState();
}

class _ShareEventBodyState extends ConsumerState<ShareEventBody> {
  String? _url;
  ShareLinkError? _error;

  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    setState(() {
      _error = null;
      _url = null;
    });
    final gateway = ref.read(shareLinkGatewayProvider), host = ref.read(shareHostProvider);
    if (gateway == null || host == null) return setState(() => _error = ShareLinkError.unavailable);
    if (ref.read(offlineProvider)) return setState(() => _error = ShareLinkError.needsNetwork);
    try {
      final issued = await gateway.issue(kind: LinkKind.event, targetId: widget.eventId, occurrenceUtc: widget.occurrenceUtc);
      if (mounted) setState(() => _url = linkUrl(LinkKind.event, host, issued.token));
    } catch (_) {
      if (mounted) setState(() => _error = ShareLinkError.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final host = ref.watch(shareHostProvider);
    final port = ref.watch(sharePortProvider);
    Widget body;
    if (_error != null) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NoteBox(key: const Key('share-error'), tone: NoteTone.warn, icon: 'cloud_off', text: switch (_error!) {
          ShareLinkError.unavailable => LinkShareStrings.unavailable,
          ShareLinkError.needsNetwork => LinkShareStrings.needNet,
          _ => LinkShareStrings.failed,
        }),
        if (_error != ShareLinkError.unavailable) ...[const SizedBox(height: AppTokens.s3), PillButton(label: LinkShareStrings.retry, kind: BtnKind.tonal, onTap: _create)],
      ]);
    } else if (_url == null) {
      body = const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator()));
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(AppTokens.s3),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Text(_url!, key: const Key('share-url'), style: ts(t.ink, AppTokens.tSm, h: 1.4)),
        ),
        const SizedBox(height: AppTokens.s3),
        Row(children: [
          Expanded(
            child: KeyedSubtree(
              key: const Key('share-copy'),
              child: PillButton(
                label: LinkShareStrings.copy,
                kind: BtnKind.tonal,
                leading: 'copy',
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: _url!));
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(LinkShareStrings.copied)));
                },
              ),
            ),
          ),
          if (port != null) ...[
            const SizedBox(width: AppTokens.s2),
            Expanded(child: KeyedSubtree(key: const Key('share-send'), child: PillButton(label: LinkShareStrings.send, leading: 'share', onTap: () => port.shareText(_url!)))),
          ],
        ]),
        const SizedBox(height: AppTokens.s3),
        Text(LinkShareStrings.previewNote, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
        if (host != null) PillButton(key: const Key('share-preview'), label: LinkShareStrings.previewShow, kind: BtnKind.text, expand: false, onTap: () => showLinkPreviewSheet(context, host: host)),
      ]);
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(LinkShareStrings.eventTitle, key: const Key('share-event-title'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          Text(widget.eventTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
          Text(LinkShareStrings.eventOpensThis, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          if (widget.recurring) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(LinkShareStrings.eventSeries, key: const Key('share-series-note'), style: ts(t.ink3, AppTokens.tSm, h: 1.4))),
          const SizedBox(height: AppTokens.s3),
          Text(LinkShareStrings.recipientSees.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
          const SizedBox(height: AppTokens.s1),
          Text(LinkShareStrings.ownTimezone, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          const SizedBox(height: AppTokens.s1),
          const NoteBox(icon: 'lock', text: LinkShareStrings.needLogin),
          const SizedBox(height: AppTokens.s4),
          Text(LinkShareStrings.link.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
          const SizedBox(height: AppTokens.s2),
          body,
        ]),
      ),
    );
  }
}
