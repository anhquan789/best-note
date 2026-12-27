import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/rescue_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

/// Đưa dữ liệu trên máy vào tài khoản sao bản ghi đính kèm CÙNG đường dẫn, nên hai tệp cơ sở dữ liệu cùng dùng một tệp trong kho (Q341):
/// gỡ ở tài khoản không được làm mất tệp của bản gốc (đăng xuất hay hoàn tác là thấy lại bản gốc).
void main() {
  late Directory docs;
  late File stored;
  setUp(() {
    docs = Directory.systemTemp.createTempSync('att_shared_');
    addTearDown(() => docs.deleteSync(recursive: true));
    stored = File('${docs.path}/attachments/u1_a.pdf')
      ..createSync(recursive: true)
      ..writeAsStringSync('x');
  });

  Future<AppDatabase> account(String uid, {required bool uses}) async {
    final db = AppDatabase(NativeDatabase(File('${docs.path}/${databaseFileNameFor(uid)}')));
    addTearDown(db.close);
    await db.notes.insert(note('n1'));
    if (uses) await db.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n1', name: 'a.pdf', sizeBytes: 1, addedBy: uid, addedAt: t0, localPath: stored.path));
    return db;
  }

  Future<void> remove() async {
    final c = ProviderContainer(overrides: [
      databaseDirProvider.overrideWithValue(() async => docs),
    ]);
    addTearDown(c.dispose);
    await c.read(localFileRemoverProvider)!([stored.path]);
  }

  test('bản gốc trên máy còn dùng tệp: giữ tệp', () async {
    await account('', uses: true);
    await account('u1', uses: false);
    await remove();
    expect(stored.existsSync(), isTrue);
  });

  test('không cơ sở dữ liệu nào còn dùng: xóa tệp', () async {
    await account('', uses: false);
    await account('u1', uses: false);
    await remove();
    expect(stored.existsSync(), isFalse);
  });

  test('không đọc được một cơ sở dữ liệu: giữ tệp, không ném lỗi', () async {
    await account('u1', uses: false);
    File('${docs.path}/${databaseFileNameFor('')}').writeAsStringSync('không phải sqlite' * 100);
    await remove();
    expect(stored.existsSync(), isTrue);
  });
}
