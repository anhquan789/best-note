import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../import/note_import.dart';
import '../import/note_importer.dart';
import '../../core/utils/ids.dart';
import 'attachments_providers.dart';
import 'database_providers.dart';
import 'editor_providers.dart';
import 'folders_providers.dart';
import 'notes_providers.dart';
import 'tags_providers.dart';

/// Tệp người dùng vừa chọn để nhập.
typedef PickedImport = ({String name, Uint8List bytes});

/// Chọn một tệp qua bộ chọn của hệ điều hành; null = người dùng hủy. Test ghi đè.
final importPickerProvider = Provider<Future<PickedImport?> Function()>((ref) => () async {
      final file = await ref.read(filePickerProvider)?.pickFile();
      if (file == null) return null;
      if (file.path.isEmpty) throw const ImportException(ImportError.broken);
      final copy = File(file.path);
      try {
        // Kiểm cỡ trước khi đọc vào bộ nhớ.
        if (file.sizeBytes > maxImportBytes) throw const ImportException(ImportError.tooLarge);
        return (name: file.name, bytes: await copy.readAsBytes());
      } finally {
        // Bộ chọn chép tệp vào kho đính kèm: đây không phải đính kèm nên xóa bản chép.
        if (await copy.exists()) await copy.delete();
      }
    });

final noteImporterProvider = Provider<NoteImporter>((ref) => NoteImporter(
      db: ref.watch(appDatabaseProvider),
      documents: ref.watch(noteDocumentsRepositoryProvider),
      actions: ref.watch(noteActionsRepositoryProvider),
      tags: ref.watch(tagsRepositoryProvider),
      folders: ref.watch(foldersRepositoryProvider),
      newId: newUuid,
    ));
