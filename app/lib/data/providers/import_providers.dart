import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/file_picker_service.dart';
import '../import/note_import.dart';
import '../import/note_importer.dart';
import '../../core/state/app_state.dart' show clockProvider;
import '../../core/utils/ids.dart';
import 'attachments_providers.dart';
import 'database_providers.dart';
import 'calendar_providers.dart';
import 'editor_providers.dart';
import 'event_notes_providers.dart';
import 'folders_providers.dart';
import 'notes_providers.dart';
import 'tags_providers.dart';
import 'tasks_providers.dart';
import 'templates_providers.dart';

/// Tệp người dùng vừa chọn để nhập.
typedef PickedImport = ({String name, Uint8List bytes});

/// Chọn một tệp qua bộ chọn của hệ điều hành; null = người dùng hủy. Test ghi đè.
final importPickerProvider = Provider<Future<PickedImport?> Function()>((ref) => () async {
      final picker = ref.read(filePickerProvider);
      // Đọc thẳng bản chép của bộ chọn rồi bỏ ngay; không đưa tệp nhập (thường là toàn bộ ghi chú) vào kho đính kèm (Q334).
      final transient = picker is TransientFilePicker ? picker as TransientFilePicker : null;
      final file = transient != null ? await transient.pickTransient() : await picker?.pickFile();
      if (file == null) return null;
      try {
        if (file.path.isEmpty) throw const ImportException(ImportError.broken);
        // Kiểm cỡ trước khi đọc vào bộ nhớ.
        if (file.sizeBytes > maxImportBytes) throw const ImportException(ImportError.tooLarge);
        return (name: file.name, bytes: await File(file.path).readAsBytes());
      } finally {
        if (transient != null) {
          await transient.release(file);
        } else if (file.path.isNotEmpty) {
          // Bộ chọn chép tệp vào kho đính kèm: đây không phải đính kèm nên xóa bản chép.
          final copy = File(file.path);
          if (await copy.exists()) await copy.delete();
        }
      }
    });

final noteImporterProvider = Provider<NoteImporter>((ref) => NoteImporter(
      db: ref.watch(appDatabaseProvider),
      documents: ref.watch(noteDocumentsRepositoryProvider),
      actions: ref.watch(noteActionsRepositoryProvider),
      tags: ref.watch(tagsRepositoryProvider),
      folders: ref.watch(foldersRepositoryProvider),
      calendar: ref.watch(calendarRepositoryProvider),
      tasks: ref.watch(tasksRepositoryProvider),
      templates: ref.watch(templatesRepositoryProvider),
      eventNotes: ref.watch(eventNotesRepositoryProvider),
      newId: newUuid,
      now: ref.watch(clockProvider),
    ));
