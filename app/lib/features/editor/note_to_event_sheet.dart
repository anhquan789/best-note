import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/meeting/text_to_event.dart';
import 'meeting_mode_sheets.dart';
import 'meeting_mode_strings.dart';

class ToEventInput {
  const ToEventInput({required this.title, required this.minute, required this.length, required this.colorIndex});
  final String title;
  final int minute, colorIndex;
  final Duration length;
}

const toEventDefaultMinute = 9 * 60;
const toEventLengths = [30, 60, 120];

/// Tên gợi ý: dòng chữ bỏ cụm ngày giờ, cắt dấu câu thừa; rỗng thì dùng [fallback].
String suggestEventTitle(String line, DateHit hit, int hitStartInLine, String fallback) {
  final s = line.replaceRange(hitStartInLine, hitStartInLine + (hit.end - hit.start), ' ');
  final cleaned = s.replaceAll(RegExp(r'\s+'), ' ').replaceAllMapped(RegExp(r' ([,.;:])'), (m) => m[1]!).replaceAll(RegExp(r'^[\s,.;:\-–—]+|[\s,.;:\-–—]+$'), '');
  return cleaned.isEmpty ? fallback : cleaned;
}

/// SCR-NOTE-TOEVENT — xác nhận tạo sự kiện từ một cụm ngày giờ. Trả null khi bỏ qua.
Future<ToEventInput?> showToEventSheet(BuildContext context, {required DateHit hit, required String initialTitle, required CalendarLabels labels}) =>
    showEventSheet<ToEventInput>(context, (_) => _ToEventSheet(hit: hit, initialTitle: initialTitle, labels: labels));

class _ToEventSheet extends StatefulWidget {
  const _ToEventSheet({required this.hit, required this.initialTitle, required this.labels});
  final DateHit hit;
  final String initialTitle;
  final CalendarLabels labels;
  @override
  State<_ToEventSheet> createState() => _ToEventSheetState();
}

class _ToEventSheetState extends State<_ToEventSheet> {
  late final _title = TextEditingController(text: widget.initialTitle);
  late int? _minute = widget.hit.ambiguous ? null : (widget.hit.minuteOfDay ?? toEventDefaultMinute);
  int _length = 60, _color = 0;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String _hm(int m) => widget.labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60));

  void _create() {
    final name = _title.text.trim();
    if (name.isEmpty) {
      setState(() => _error = MeetingModeStrings.emptyName);
      return;
    }
    Navigator.of(context).pop(ToEventInput(title: name, minute: _minute!, length: Duration(minutes: _length), colorIndex: _color));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget label(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Text(s, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)));
    final hit = widget.hit;
    return SheetFrame(
      title: MeetingModeStrings.sheetTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SheetTextBox(fieldKey: const Key('toevent-title'), controller: _title, hint: MeetingModeStrings.eventName, label: MeetingModeStrings.eventName, error: _error, onChanged: (_) => setState(() => _error = null)),
        const SizedBox(height: AppTokens.s3),
        Text(widget.labels.dayLabel(hit.day), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
        if (hit.ambiguous) ...[
          label(MeetingModeStrings.askTime),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final m in hit.askMinutes) KeyedSubtree(key: Key('toevent-time-$m'), child: ChoiceChipBox(label: _hm(m), selected: _minute == m, onTap: () => setState(() => _minute = m))),
          ]),
        ] else ...[
          const SizedBox(height: AppTokens.s1),
          Text(_hm(_minute!), style: ts(t.ink2, AppTokens.tBody)),
          if (hit.minuteOfDay == null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(MeetingModeStrings.noTimeNote, style: ts(t.ink3, AppTokens.tXs))),
        ],
        label(MeetingModeStrings.duration),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final m in toEventLengths) KeyedSubtree(key: Key('toevent-len-$m'), child: ChoiceChipBox(label: MeetingModeStrings.minutes(m), selected: _length == m, onTap: () => setState(() => _length = m))),
        ]),
        label(MeetingModeStrings.color),
        Wrap(children: [
          for (var i = 0; i < t.eventColors.length; i++)
            Semantics(
              button: true,
              selected: _color == i,
              label: '${MeetingModeStrings.color} ${i + 1}',
              excludeSemantics: true,
              child: GestureDetector(
                key: Key('toevent-color-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _color = i),
                child: SizedBox(
                  width: AppTokens.touchMin,
                  height: AppTokens.touchMin,
                  child: Center(
                    child: Container(
                      width: AppTokens.s8,
                      height: AppTokens.s8,
                      decoration: BoxDecoration(color: t.eventColors[i], shape: BoxShape.circle, border: _color == i ? Border.all(color: t.ink, width: AppTokens.strokeStrong) : null),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ]),
      actions: Row(children: [
        Expanded(child: KeyedSubtree(key: const Key('toevent-skip'), child: PillButton(label: MeetingModeStrings.skip, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: KeyedSubtree(key: const Key('toevent-create'), child: PillButton(label: MeetingModeStrings.create, leading: 'check', onTap: _minute == null ? null : _create))),
      ]),
    );
  }
}
