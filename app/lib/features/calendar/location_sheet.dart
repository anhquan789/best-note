import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/event_fields.dart';
import 'calendar_strings.dart';
import '../../core/widgets/sheet_parts.dart';

/// SCR-CAL-LOCATION — sheet nhập địa điểm hoặc liên kết họp. Trả về chuỗi đã cắt khoảng trắng; null khi hủy/đóng.
/// Chưa có "Tạo liên kết họp trực tuyến" và "Gần đây" của prototype (cần tích hợp bên ngoài, xem Google Calendar ở lộ trình sau).
Future<String?> showLocationSheet(BuildContext context, {required String initial, required bool canEdit}) =>
    showEventSheet<String>(context, (_) => LocationSheet(initial: initial, canEdit: canEdit));

bool looksLikeLink(String s) => RegExp(r'^https?://\S+$', caseSensitive: false).hasMatch(s.trim());

class LocationSheet extends StatefulWidget {
  const LocationSheet({super.key, required this.initial, required this.canEdit});
  final String initial;
  final bool canEdit;

  @override
  State<LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<LocationSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = _ctrl.text;
    final error = validateEventLocation(text);
    return SheetFrame(
      title: CalendarStrings.locationTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!widget.canEdit) ...[const NoteBox(icon: 'lock', text: CalendarStrings.locationLocked), const SizedBox(height: AppTokens.s3)],
        SheetField(
          fieldKey: const Key('loc-field'),
          controller: _ctrl,
          hint: CalendarStrings.locationHint,
          icon: 'map_pin',
          label: CalendarStrings.locationTitle,
          enabled: widget.canEdit,
          error: error != null,
          onChanged: (_) => setState(() {}),
          trailing: text.isEmpty || !widget.canEdit
              ? null
              : Semantics(
                  button: true,
                  label: CalendarStrings.clear,
                  child: GestureDetector(
                    key: const Key('loc-clear'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(_ctrl.clear),
                    child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.ink2))),
                  ),
                ),
        ),
        if (error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(error, key: const Key('loc-error'), style: ts(t.danger, 12))),
        if (looksLikeLink(text))
          Container(
            key: const Key('loc-link-preview'),
            margin: const EdgeInsets.only(top: AppTokens.s3),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Row(children: [
              AppIcon.sm('video', color: t.info),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(CalendarStrings.locationLink, style: ts(t.info, 14, w: FontWeight.w600))),
            ]),
          ),
        const SizedBox(height: AppTokens.s3),
        Text(CalendarStrings.locationNote, style: ts(t.ink3, 12)),
      ]),
      actions: SheetActions(prefix: 'loc', canEdit: widget.canEdit, doneEnabled: error == null, onDone: () => Navigator.of(context).pop(_ctrl.text.trim())),
    );
  }
}
