import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/notes_prefs.dart';
import 'prefs_widgets.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-NOTES (Gói WP-15, lát 4): cài đặt trình soạn thảo, theo tài khoản. Ngoại tuyến vẫn đổi được.
class NotesPrefsPage extends ConsumerStatefulWidget {
  const NotesPrefsPage({super.key});

  @override
  ConsumerState<NotesPrefsPage> createState() => _NotesPrefsPageState();
}

class _NotesPrefsPageState extends ConsumerState<NotesPrefsPage> {
  final _try = TextEditingController();
  var _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Chữ mẫu theo ngôn ngữ: gán một lần khi đã có ngữ cảnh (không ghi đè chữ người dùng gõ).
    if (!_seeded) {
      _seeded = true;
      _try.text = context.l10n.settingsPrefsNotesTryFallback;
    }
  }

  @override
  void dispose() {
    _try.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final folders = ref.watch(foldersProvider).asData?.value;
    final p = readNotesPrefs(ref.watch(scopedSettingsProvider), knownFolderIds: folders == null ? null : {for (final f in folders) f.id});
    final n = ref.read(scopedSettingsProvider.notifier);
    final lines = checklistPreview(_try.text, enabled: p.autoChecklist);
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsPrefsNotesTitle,
        children: [
          Text(context.l10n.settingsPrefsNotesLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          SmHead(context.l10n.settingsPrefsNotesTryHead),
          SmCard(
            padding: const EdgeInsets.all(AppTokens.s4),
            children: [
              TextField(
                key: const Key('notes-try'),
                controller: _try,
                minLines: 3,
                maxLines: 5,
                onChanged: (_) => setState(() {}),
                style: ts(t.ink, AppTokens.tBody),
                decoration: InputDecoration(hintText: context.l10n.settingsPrefsNotesTryHint),
                spellCheckConfiguration: p.spell && WidgetsBinding.instance.platformDispatcher.nativeSpellCheckServiceDefined ? const SpellCheckConfiguration() : const SpellCheckConfiguration.disabled(),
              ),
              const SizedBox(height: AppTokens.s3),
              MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(1) * p.fontScale / 100)),
                child: Column(
                  key: const Key('notes-preview'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final l in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppTokens.s1),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (l.isTask) ...[
                              l.done
                                  ? AppIcon('check', size: AppTokens.s5, color: t.success)
                                  : Container(width: AppTokens.s5, height: AppTokens.s5, decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: t.ink3))),
                              const SizedBox(width: AppTokens.s2),
                            ],
                            Expanded(child: Text(l.text, style: ts(l.done ? t.ink3 : t.ink, AppTokens.tBody, h: p.lineHeight / 100))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SmHead(context.l10n.settingsPrefsNotesSizeHead),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final v in notesFontScaleChoices) SmChoice(key: Key('notes-size-$v'), label: settingsTextPercent(v), selected: p.fontScale == v, onTap: () => n.set(defNotesFontScale, v)),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.settingsPrefsNotesSizeNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          SmHead(context.l10n.settingsPrefsNotesLineHead),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final v in notesLineHeightChoices) SmChoice(key: Key('notes-line-$v'), label: context.l10n.settingsPrefsLineHeightName(v), selected: p.lineHeight == v, onTap: () => n.set(defNotesLineHeight, v)),
          ]),
          const SizedBox(height: AppTokens.s6),
          SmCard(children: [
            SmSwitchRow(id: 'notes-auto', title: context.l10n.settingsPrefsNotesAutoChecklist, hint: context.l10n.settingsPrefsNotesAutoChecklistHint, value: p.autoChecklist, onChanged: (v) => n.set(defNotesAutoChecklist, v)),
            SmSwitchRow(id: 'notes-spell', title: context.l10n.settingsPrefsNotesSpell, hint: context.l10n.settingsPrefsNotesSpellHint, value: p.spell, onChanged: (v) => n.set(defNotesSpell, v)),
            SmSwitchRow(id: 'notes-last', title: context.l10n.settingsPrefsNotesOpenLast, hint: context.l10n.settingsPrefsNotesOpenLastHint, value: p.openLast, onChanged: (v) => n.set(defNotesOpenLast, v)),
          ]),
          SmHead(context.l10n.settingsPrefsNotesFolderHead),
          SmCard(children: [
            PrefOption(key: const Key('notes-folder-none'), title: context.l10n.settingsPrefsNotesFolderNone, selected: p.folderId.isEmpty, onTap: () => n.set(defNotesFolder, '')),
            for (final f in folders ?? const []) PrefOption(key: Key('notes-folder-${f.id}'), title: f.name, selected: p.folderId == f.id, onTap: () => n.set(defNotesFolder, f.id)),
          ]),
          const SizedBox(height: AppTokens.s6),
          PillButton(key: const Key('notes-reset'), label: context.l10n.settingsPrefsReset, kind: BtnKind.outline, onTap: () => n.resetNotes()),
        ],
      ),
    );
  }
}
