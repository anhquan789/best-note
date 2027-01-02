import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/byte_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/storage_providers.dart';
import '../../data/storage/local_storage_usage.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';

/// SCR-SET-STORAGE — dung lượng DB trên máy và số bản ghi theo loại.
/// Chưa có ảnh, tệp đính kèm, bộ nhớ đệm nên chưa có nút xóa hay tự dọn.
/// TODO(chờ chủ dự án): theo không gian làm việc, xóa bộ nhớ đệm, tự dọn (khi có ảnh/tệp/bộ nhớ đệm thật).
class StoragePage extends ConsumerWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final usage = ref.watch(localStorageUsageProvider);

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));

    Widget row(String id, String icon, String label, int n) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          child: Semantics(
            label: '$label: $n',
            excludeSemantics: true,
            child: Row(children: [
              AppIcon(icon, color: t.ink2),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
              const SizedBox(width: AppTokens.s2),
              Text('$n', key: Key('storage-$id-count'), style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700)),
            ]),
          ),
        );

    Widget body(LocalStorageUsage u) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.settingsStorageTotal, style: ts(t.ink3, AppTokens.tSm)),
              const SizedBox(height: AppTokens.s1),
              Text(formatBytes(u.dbBytes, lang: context.l10n.localeName), key: const Key('storage-total'), style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800)),
            ]),
          ),
          head(context.l10n.settingsStorageKinds),
          Container(
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(children: [
              row('notes', 'note', context.l10n.settingsStorageNotes, u.notes),
              Divider(height: 1, color: t.line),
              row('trashed', 'trash', context.l10n.settingsStorageTrashed, u.trashedNotes),
              Divider(height: 1, color: t.line),
              row('events', 'calendar', context.l10n.settingsStorageEvents, u.events),
              Divider(height: 1, color: t.line),
              row('tasks', 'checklist', context.l10n.settingsStorageTasks, u.tasks),
              Divider(height: 1, color: t.line),
              row('pending', 'cloud_sync', context.l10n.settingsStoragePending, u.pendingChanges),
            ]),
          ),
          const SizedBox(height: AppTokens.s4),
          NoteBox(key: Key('storage-note-no-cache'), icon: 'info', text: context.l10n.settingsStorageNoCache),
        ]);

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsStorageTitle, children: [
        usage.when(
          data: body,
          loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: AppTokens.s8), child: Center(child: CircularProgressIndicator(key: Key('storage-loading')))),
          error: (_, _) => Column(children: [
            NoteBox(key: Key('storage-error'), tone: NoteTone.danger, icon: 'cloud_off', text: context.l10n.settingsStorageError),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('storage-retry'), label: context.l10n.settingsStorageRetry, kind: BtnKind.tonal, onTap: () => ref.invalidate(localStorageUsageProvider)),
          ]),
        ),
      ]),
    );
  }
}
