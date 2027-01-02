import 'package:flutter/material.dart';
import '../../data/db/db_health.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/import/note_import.dart';
import '../../data/import/note_importer.dart';
import '../../data/providers/import_providers.dart';
import '../../data/providers/members_providers.dart';
import '../../l10n/l10n.dart';
import 'subpage_scaffold.dart';

/// Số tiêu đề hiện trong bản xem trước.
const _previewTitles = 5;

/// Cài đặt → Dữ liệu → Nhập ghi chú (Q283): chọn tệp → xem trước → nhập thành ghi chú mới → có thể hoàn tác.
class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  ImportPreview? _preview;
  ImportResult? _result;
  String? _error;
  int _newFolders = 0;
  bool _busy = false, _stop = false, _stopped = false;
  (int, int)? _progress;

  /// Đã hoàn tác: số ghi chú vào thùng rác (0: xóa hết).
  int? _undone;

  Future<void> _guard(Future<void> Function() op) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _stopped = false;
    });
    try {
      await op();
    } on ImportException catch (e) {
      if (mounted) {
        setState(() => _error = switch (e.error) {
              ImportError.tooLarge => context.l10n.importErrTooLarge,
              ImportError.tooMany => context.l10n.importErrTooMany(maxImportNotes),
              ImportError.tooManyItems => context.l10n.importErrTooManyItems,
              ImportError.wrongType => context.l10n.importErrType,
              ImportError.broken => context.l10n.importErrBroken,
              ImportError.empty => context.l10n.importErrEmpty,
              ImportError.encrypted => context.l10n.importErrEncrypted,
            });
      }
    } on ImportCancelled {
      if (mounted) setState(() => _stopped = true);
    } catch (e) {
      if (mounted) setState(() => _error = isDiskFull(e) ? context.l10n.dbFailFull : context.l10n.importErrFailed);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _pick() => _guard(() async {
        final file = await ref.read(importPickerProvider)();
        if (file == null || !mounted) return;
        setState(() {
          _preview = null;
          _result = null;
          _undone = null;
        });
        final preview = await readNoteImport(file.name, file.bytes);
        final folders = await ref.read(noteImporterProvider).newFolderCount(preview);
        if (mounted) {
          setState(() {
            _preview = preview;
            _newFolders = folders;
          });
        }
      });

  Future<void> _confirm() => _guard(() async {
        var members = const <String>{};
        try {
          members = {for (final m in await ref.read(membersProvider.future)) m.id};
        } catch (_) {
          // Tệp có người tham gia mà chưa tải được thành viên thì dừng (nhập tiếp là mất người tham gia mà không ai biết).
          if (_preview!.events.any((e) => e.attendees.isNotEmpty)) rethrow;
        }
        _stop = false;
        // Rời màn này thì lượt nhập cũng dừng (được hoàn lại), không chạy ngầm không ai biết.
        final result = await ref.read(noteImporterProvider).run(_preview!, members: members, isCancelled: () => _stop || !mounted, onProgress: (done, total) {
          final last = _progress;
          // Vẽ lại khi phần trăm đổi, không phải sau mỗi mục.
          if (mounted && (last == null || last.$2 != total || last.$1 * 100 ~/ total != done * 100 ~/ total)) setState(() => _progress = (done, total));
        });
        if (mounted) {
          setState(() {
            _result = result;
            _preview = null;
          });
        }
      });

  Future<void> _undo() => _guard(() async {
        final trashed = await ref.read(noteImporterProvider).undo(_result!);
        if (mounted) {
          setState(() {
            _result = null;
            _undone = trashed;
          });
        }
      });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final preview = _preview, result = _result;
    final skipped = preview == null
        ? const <String>[]
        : [
            if (preview.trashed > 0) l.importSkipTrashed(preview.trashed),
            if (preview.locked > 0) l.importSkipLocked(preview.locked),
            if (preview.tooLarge > 0) l.importSkipTooLarge(preview.tooLarge),
            if (preview.badBlocks > 0) l.importSkipBlocks(preview.badBlocks),
            if (preview.images > 0) l.importSkipImages(preview.images),
            if (preview.badItems > 0) l.importSkipItems(preview.badItems),
          ];
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: l.importTitle, children: [
        if (!canEdit)
          NoteBox(tone: NoteTone.neutral, icon: 'info', text: l.importViewOnly)
        else ...[
          Text(l.importLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: const Key('import-error'), tone: NoteTone.danger, icon: 'alert', text: _error!)),
          if (preview != null) ...[
            Text(l.importCount(preview.notes.length), style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s2),
            for (final n in preview.notes.take(_previewTitles)) Text('• ${n.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, h: 1.6)),
            if (preview.notes.length > _previewTitles) Text(l.importMore(preview.notes.length - _previewTitles), style: ts(t.ink3, AppTokens.tSm)),
            if (preview.events.length + preview.tasks.length + preview.templates.length > 0)
              Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(l.importAlso(preview.events.length, preview.tasks.length, preview.templates.length), style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
            if (_newFolders > 0) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(l.importNewFolders(_newFolders), style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
            if (skipped.isNotEmpty) ...[
              const SizedBox(height: AppTokens.s4),
              Text(l.importSkipHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
              for (final line in skipped) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(line, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
            ],
            const SizedBox(height: AppTokens.s4),
            if (_progress case (final done, final total)) ...[
              // Vùng tự đọc chỉ đổi theo từng phần mười: nhập hàng nghìn mục mà đọc từng mục thì không nghe được gì khác.
              Semantics(
                key: const Key('import-progress'),
                container: true,
                liveRegion: true,
                label: l.importProgress(total == 0 ? 0 : (done * 10 ~/ total) * total ~/ 10, total),
                excludeSemantics: true,
                child: Text(l.importProgress(done, total), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
              ),
              const SizedBox(height: AppTokens.s1),
              LinearProgressIndicator(value: total == 0 ? null : done / total, color: t.primary, backgroundColor: t.surface2),
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('import-stop'), label: l.importStop, kind: BtnKind.outline, onTap: () => _stop = true),
              const SizedBox(height: AppTokens.s2),
            ],
            if (_stopped) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: Semantics(liveRegion: true, child: NoteBox(tone: NoteTone.neutral, icon: 'info', text: l.importStopped))),
            PillButton(key: const Key('import-confirm'), label: preview.events.isEmpty && preview.tasks.isEmpty && preview.templates.isEmpty ? l.importConfirm(preview.notes.length) : l.importConfirmItems, onTap: _busy ? null : _confirm),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: l.importCancel, kind: BtnKind.text, onTap: _busy ? null : () => setState(() => _preview = null)),
          ] else ...[
            if (result != null) ...[
              Semantics(liveRegion: true, child: NoteBox(tone: NoteTone.ok, icon: 'check', text: result.eventIds.isEmpty && result.taskIds.isEmpty && result.templateIds.isEmpty ? l.importDone(result.noteIds.length) : l.importDoneItems(result.noteIds.length, result.eventIds.length, result.taskIds.length, result.templateIds.length))),
              const SizedBox(height: AppTokens.s3),
              PillButton(key: const Key('import-undo'), label: l.importUndo, kind: BtnKind.tonal, onTap: _busy ? null : _undo),
              const SizedBox(height: AppTokens.s2),
            ],
            if (_undone case final trashed?) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: Semantics(liveRegion: true, child: NoteBox(tone: NoteTone.neutral, icon: 'info', text: trashed == 0 ? l.importUndoneAll : l.importUndoneTrash(trashed)))),
            PillButton(key: const Key('import-pick'), label: l.importPick, leading: 'file', onTap: _busy ? null : _pick),
          ],
        ],
      ]),
    );
  }
}
