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
import 'settings_prefs_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-NOTES (Gói WP-15, lát 4): cài đặt trình soạn thảo, theo tài khoản. Ngoại tuyến vẫn đổi được.
class NotesPrefsPage extends ConsumerStatefulWidget {
  const NotesPrefsPage({super.key});

  @override
  ConsumerState<NotesPrefsPage> createState() => _NotesPrefsPageState();
}

class _NotesPrefsPageState extends ConsumerState<NotesPrefsPage> {
  final _try = TextEditingController(text: PrefsStrings.notesTryFallback);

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
        title: PrefsStrings.notesTitle,
        children: [
          Text(PrefsStrings.notesLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SmHead(PrefsStrings.notesTryHead),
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
                decoration: const InputDecoration(hintText: PrefsStrings.notesTryHint),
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
          const SmHead(PrefsStrings.notesSizeHead),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final v in notesFontScaleChoices) SmChoice(key: Key('notes-size-$v'), label: PrefsStrings.percent(v), selected: p.fontScale == v, onTap: () => n.set(defNotesFontScale, v)),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(PrefsStrings.notesSizeNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SmHead(PrefsStrings.notesLineHead),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final v in notesLineHeightChoices) SmChoice(key: Key('notes-line-$v'), label: PrefsStrings.lineHeight(v), selected: p.lineHeight == v, onTap: () => n.set(defNotesLineHeight, v)),
          ]),
          const SizedBox(height: AppTokens.s6),
          SmCard(children: [
            SmSwitchRow(id: 'notes-auto', title: PrefsStrings.notesAutoChecklist, hint: PrefsStrings.notesAutoChecklistHint, value: p.autoChecklist, onChanged: (v) => n.set(defNotesAutoChecklist, v)),
            SmSwitchRow(id: 'notes-spell', title: PrefsStrings.notesSpell, hint: PrefsStrings.notesSpellHint, value: p.spell, onChanged: (v) => n.set(defNotesSpell, v)),
            SmSwitchRow(id: 'notes-last', title: PrefsStrings.notesOpenLast, hint: PrefsStrings.notesOpenLastHint, value: p.openLast, onChanged: (v) => n.set(defNotesOpenLast, v)),
          ]),
          const SmHead(PrefsStrings.notesFolderHead),
          SmCard(children: [
            PrefOption(key: const Key('notes-folder-none'), title: PrefsStrings.notesFolderNone, selected: p.folderId.isEmpty, onTap: () => n.set(defNotesFolder, '')),
            for (final f in folders ?? const []) PrefOption(key: Key('notes-folder-${f.id}'), title: f.name, selected: p.folderId == f.id, onTap: () => n.set(defNotesFolder, f.id)),
          ]),
          const SizedBox(height: AppTokens.s6),
          PillButton(key: const Key('notes-reset'), label: PrefsStrings.reset, kind: BtnKind.outline, onTap: () => n.resetNotes()),
        ],
      ),
    );
  }
}
