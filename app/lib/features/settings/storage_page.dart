import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/byte_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/storage_providers.dart';
import '../../data/storage/local_storage_usage.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-STORAGE — dung lượng DB trên máy và số bản ghi theo loại.
/// Chưa có ảnh, tệp đính kèm, bộ nhớ đệm nên chưa có nút xóa hay tự dọn.
/// TODO: theo không gian làm việc, xóa bộ nhớ đệm, tự dọn (khi có ảnh/tệp/bộ nhớ đệm thật).
class StoragePage extends ConsumerWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final usage = ref.watch(localStorageUsageProvider);

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 8), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, 12, w: FontWeight.w800))));

    Widget row(String id, String icon, String label, int n) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Semantics(
            label: '$label: $n',
            excludeSemantics: true,
            child: Row(children: [
              AppIcon(icon, color: t.ink2),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: ts(t.ink, 16, w: FontWeight.w700))),
              const SizedBox(width: 8),
              Text('$n', key: Key('storage-$id-count'), style: ts(t.ink2, 16, w: FontWeight.w700)),
            ]),
          ),
        );

    Widget body(LocalStorageUsage u) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(SettingsStrings.storageTotal, style: ts(t.ink3, 14)),
              const SizedBox(height: 4),
              Text(formatBytes(u.dbBytes), key: const Key('storage-total'), style: ts(t.ink, 28, w: FontWeight.w800)),
            ]),
          ),
          head(SettingsStrings.storageKinds),
          Container(
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(children: [
              row('notes', 'note', SettingsStrings.storageNotes, u.notes),
              Divider(height: 1, color: t.line),
              row('trashed', 'trash', SettingsStrings.storageTrashed, u.trashedNotes),
              Divider(height: 1, color: t.line),
              row('events', 'calendar', SettingsStrings.storageEvents, u.events),
              Divider(height: 1, color: t.line),
              row('tasks', 'checklist', SettingsStrings.storageTasks, u.tasks),
              Divider(height: 1, color: t.line),
              row('pending', 'cloud_sync', SettingsStrings.storagePending, u.pendingChanges),
            ]),
          ),
          const SizedBox(height: 16),
          const NoteBox(key: Key('storage-note-no-cache'), icon: 'info', text: SettingsStrings.storageNoCache),
        ]);

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.storageTitle, children: [
        usage.when(
          data: body,
          loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Center(child: CircularProgressIndicator(key: Key('storage-loading')))),
          error: (_, _) => Column(children: [
            const NoteBox(key: Key('storage-error'), tone: NoteTone.danger, icon: 'cloud_off', text: SettingsStrings.storageError),
            const SizedBox(height: 12),
            PillButton(key: const Key('storage-retry'), label: SettingsStrings.storageRetry, kind: BtnKind.tonal, onTap: () => ref.invalidate(localStorageUsageProvider)),
          ]),
        ),
      ]),
    );
  }
}
