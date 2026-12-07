import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/note_document.dart';
import '../../data/sync/note_merge.dart';
import '../../data/sync/three_way_merge.dart';
import '../settings/settings_more_widgets.dart';
import '../settings/subpage_scaffold.dart';
import 'edit_sim_strings.dart';

DocBlock _p(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

/// Bản gốc mẫu lúc mất mạng (dữ liệu minh hoạ; nội dung hiển thị lấy từ đây).
final _base = NoteDocument(id: 'demo', title: 'Họp kế hoạch quý 4', revision: 1, blocks: [_p('goal', 'Mục tiêu: ra bản beta trước 15/12.'), _p('date', 'Ngày beta: 15/12'), _p('todo', 'Việc cần làm: chốt phạm vi.')]);

enum _Scenario { different, same }

enum _Phase { idle, offline, conflict, merged }

NoteDocument _edit(NoteDocument d, Map<String, String> changes) => d.copyWith(blocks: [for (final b in d.blocks) changes.containsKey(b.id) ? b.copyWith(text: changes[b.id]) : b]);

/// SCR-EDIT-OFFLINE (Gói WP-07, lát 2): mô phỏng "sửa ngoại tuyến rồi gộp" với logic gộp thật (`mergeThreeWay` + `applyMerge`).
/// Trạng thái: mặc định (chờ chọn), ngoại tuyến (hàng đợi), xung đột (chọn giữ bản nào), đã gộp (không mất chữ).
class MergeLabPage extends ConsumerStatefulWidget {
  const MergeLabPage({super.key});

  @override
  ConsumerState<MergeLabPage> createState() => _MergeLabPageState();
}

class _MergeLabPageState extends ConsumerState<MergeLabPage> {
  _Scenario? _sc;
  var _phase = _Phase.idle;
  late NoteDocument _mine, _theirs;
  MergeResult? _result;
  final _choices = <String, MergeChoice>{};
  NoteDocument? _merged;

  void _pick(_Scenario s) {
    setState(() {
      _sc = s;
      _phase = _Phase.offline;
      _choices.clear();
      _merged = null;
      _result = null;
      if (s == _Scenario.different) {
        _mine = _edit(_base, {'goal': 'Mục tiêu: ra bản beta trước 15/12 và 50 người dùng thử.'});
        _theirs = _edit(_base, {'todo': 'Việc cần làm: chốt phạm vi, gửi báo giá cho khách.'});
      } else {
        _mine = _edit(_base, {'date': 'Ngày beta: 10/12'});
        _theirs = _edit(_base, {'date': 'Ngày beta: 20/12'});
      }
    });
  }

  void _goOnline() {
    final r = mergeThreeWay(_base, _mine, _theirs);
    setState(() {
      _result = r;
      if (r.conflictCount == 0) {
        _merged = applyMerge(r, const {});
        _phase = _Phase.merged;
      } else {
        _phase = _Phase.conflict;
      }
    });
  }

  void _apply() => setState(() {
        _merged = applyMerge(_result!, _choices);
        _phase = _Phase.merged;
      });

  void _reset() => setState(() {
        _sc = null;
        _phase = _Phase.idle;
        _result = null;
        _merged = null;
        _choices.clear();
      });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);

    Widget block(DocBlock b, {bool changed = false, String? tag}) => Container(
          margin: const EdgeInsets.only(bottom: AppTokens.s1),
          padding: const EdgeInsets.all(AppTokens.s3),
          decoration: BoxDecoration(color: changed ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(b.text, style: ts(t.ink, AppTokens.tSm, h: 1.4, w: changed ? FontWeight.w700 : FontWeight.w400))),
            if (tag != null) Padding(padding: const EdgeInsets.only(left: AppTokens.s2), child: Text(tag, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
          ]),
        );

    Widget docCard(String head, NoteDocument d, {NoteDocument? against, Key? key}) => SmCard(key: key, padding: const EdgeInsets.all(AppTokens.s4), children: [
          Text(head, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          for (final b in d.blocks) block(b, changed: against != null && against.blocks.where((x) => x.id == b.id).firstOrNull?.text != b.text),
        ]);

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: EditSimStrings.mergeTitle,
        children: [
          if (offline || _phase == _Phase.offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('merge-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: EditSimStrings.mergeOffline)),
          Text(EditSimStrings.mergeLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            SmChoice(key: const Key('merge-sc-different'), label: EditSimStrings.mergeScenarioDiff, selected: _sc == _Scenario.different, onTap: () => _pick(_Scenario.different)),
            SmChoice(key: const Key('merge-sc-same'), label: EditSimStrings.mergeScenarioSame, selected: _sc == _Scenario.same, onTap: () => _pick(_Scenario.same)),
          ]),
          const SmHead(EditSimStrings.mergeBaseHead),
          docCard(EditSimStrings.mergeBaseHead, _base, key: const Key('merge-base')),
          if (_phase == _Phase.idle) ...[
            const SizedBox(height: AppTokens.s3),
            Text(EditSimStrings.mergeIdle, key: const Key('merge-idle'), style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
          ] else ...[
            const SizedBox(height: AppTokens.s3),
            docCard(EditSimStrings.mergeMineHead, _mine, against: _base, key: const Key('merge-mine')),
            const SizedBox(height: AppTokens.s3),
            docCard(EditSimStrings.mergeTheirsHead, _theirs, against: _base, key: const Key('merge-theirs')),
          ],
          if (_phase == _Phase.offline) ...[
            const SizedBox(height: AppTokens.s3),
            Text(EditSimStrings.mergeQueue, key: const Key('merge-queue'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('merge-go'), label: EditSimStrings.mergeOnline, leading: 'cloud_sync', onTap: _goOnline),
          ],
          if (_phase == _Phase.conflict) ...[
            const SmHead(EditSimStrings.mergeConflictHead),
            Text(EditSimStrings.mergeConflictText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s3),
            for (final c in _result!.segments.whereType<ConflictBlock>()) ...[
              SmCard(key: Key('merge-conflict-${c.blockId}'), padding: const EdgeInsets.all(AppTokens.s4), children: [
                block(c.mine, tag: EditSimStrings.blockMine),
                block(c.theirs, tag: EditSimStrings.blockTheirs),
                const SizedBox(height: AppTokens.s2),
                Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                  SmChoice(key: Key('merge-mine-${c.blockId}'), label: EditSimStrings.mergeKeepMine, selected: _choices[c.blockId] == MergeChoice.mine, onTap: () => setState(() => _choices[c.blockId] = MergeChoice.mine)),
                  SmChoice(key: Key('merge-theirs-${c.blockId}'), label: EditSimStrings.mergeKeepTheirs, selected: _choices[c.blockId] == MergeChoice.theirs, onTap: () => setState(() => _choices[c.blockId] = MergeChoice.theirs)),
                  SmChoice(key: Key('merge-both-${c.blockId}'), label: EditSimStrings.mergeKeepBoth, selected: (_choices[c.blockId] ?? MergeChoice.both) == MergeChoice.both, onTap: () => setState(() => _choices[c.blockId] = MergeChoice.both)),
                ]),
              ]),
              const SizedBox(height: AppTokens.s3),
            ],
            PillButton(key: const Key('merge-apply'), label: EditSimStrings.mergeApply, onTap: _apply),
          ],
          if (_phase == _Phase.merged && _merged != null) ...[
            const SmHead(EditSimStrings.mergedHead),
            Text(EditSimStrings.mergedAuto(_result!.autoMerged), key: const Key('merge-auto'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            const SizedBox(height: AppTokens.s2),
            Semantics(liveRegion: true, child: docCard(EditSimStrings.mergedHead, _merged!, key: const Key('merge-result'))),
          ],
          if (_phase != _Phase.idle) ...[
            const SizedBox(height: AppTokens.s4),
            PillButton(key: const Key('merge-reset'), label: EditSimStrings.mergeAgain, kind: BtnKind.outline, onTap: _reset),
          ],
        ],
      ),
    );
  }
}
