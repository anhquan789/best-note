import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:best_note/data/storage/file_picker_plugin.dart';
import 'package:best_note/data/storage/local_file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/wait_until.dart';
import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Bộ chọn thô giả: trả danh sách định sẵn (hoặc ném) thay cho cửa sổ chọn tệp của hệ điều hành.
class _Raw implements RawFilePicker {
  _Raw(this.result, {this.error});
  final List<RawPick> result;
  final Object? error;
  bool? lastImages;
  bool? lastMultiple;
  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async {
    lastImages = images;
    lastMultiple = multiple;
    if (error != null) throw error!;
    return result;
  }
}

late Directory tmp, store;

Future<String> makeFile(String name, int bytes) async {
  final f = File(p.join(tmp.path, name));
  await f.writeAsBytes(List.filled(bytes, 7));
  return f.path;
}

LocalFilePickerService svc(RawFilePicker raw) => LocalFilePickerService(raw: raw, storeDir: () async => store, newId: () => 'id1');

/// Q146 (R0): bộ chọn tệp/ảnh thật cho bản release: sao chép vào kho cục bộ, hủy/từ chối không tạo gì.
void main() {
  setUpAll(loadTestFonts);
  setUp(() {
    tmp = Directory.systemTemp.createTempSync('picker_src');
    store = Directory(p.join(Directory.systemTemp.createTempSync('picker_dst').path, 'attachments'));
  });
  tearDown(() {
    tmp.deleteSync(recursive: true);
    if (store.parent.existsSync()) store.parent.deleteSync(recursive: true);
  });

  group('LocalFilePickerService', () {
    test('chọn tệp: sao chép vào kho cục bộ, trả tên gốc, cỡ thật và đường dẫn trong kho', () async {
      final src = await makeFile('Bao-gia.pdf', 1234);
      final raw = _Raw([RawPick(name: 'Bao-gia.pdf', path: src)]);
      final f = (await svc(raw).pickFile())!;
      expect((f.name, f.sizeBytes), ('Bao-gia.pdf', 1234));
      expect(p.isWithin(store.path, f.path), isTrue, reason: 'nằm trong kho cục bộ, không phải thư mục tạm của bộ chọn');
      expect(File(f.path).lengthSync(), 1234);
      expect(File(src).existsSync(), isTrue, reason: 'không xóa tệp gốc của người dùng');
      expect((raw.lastImages, raw.lastMultiple), (false, false));
    });
    test('chọn ảnh: nhiều ảnh, mỗi ảnh một bản sao khác tên, bộ chọn được hỏi đúng loại', () async {
      var n = 0;
      final a = await makeFile('a.jpg', 10), b = await makeFile('b.png', 20);
      final raw = _Raw([RawPick(name: 'a.jpg', path: a), RawPick(name: 'b.png', path: b)]);
      final s = LocalFilePickerService(raw: raw, storeDir: () async => store, newId: () => 'id${n++}');
      final fs = await s.pickImages();
      expect(fs.map((f) => f.name), ['a.jpg', 'b.png']);
      expect(fs.map((f) => f.sizeBytes), [10, 20]);
      expect(fs[0].path, isNot(fs[1].path));
      expect((raw.lastImages, raw.lastMultiple), (true, true));
    });
    test('ảnh chụp từ lâu: bản sao mang giờ LÚC CHỌN (iOS chép cả giờ cũ), để bộ dọn tệp mồ côi không xóa nhầm', () async {
      final src = await makeFile('cu.jpg', 3);
      File(src).setLastModifiedSync(DateTime.now().subtract(const Duration(days: 400)));
      final f = (await svc(_Raw([RawPick(name: 'cu.jpg', path: src)])).pickFile())!;
      expect(File(f.path).lastModifiedSync().isAfter(DateTime.now().subtract(const Duration(hours: 1))), isTrue);
    });

    test('trùng tên giữa các lần chọn không ghi đè nhau (tiền tố id)', () async {
      final src = await makeFile('x.txt', 5);
      var n = 0;
      final s = LocalFilePickerService(raw: _Raw([RawPick(name: 'x.txt', path: src)]), storeDir: () async => store, newId: () => 'id${n++}');
      final a = (await s.pickFile())!, b = (await s.pickFile())!;
      expect(a.path, isNot(b.path));
      expect(File(a.path).existsSync() && File(b.path).existsSync(), isTrue);
    });
    test('người dùng hủy: pickFile trả null, pickImages trả rỗng, không tạo gì trong kho', () async {
      final s = svc(_Raw(const []));
      expect(await s.pickFile(), isNull);
      expect(await s.pickImages(), isEmpty);
      expect(store.existsSync() ? store.listSync() : const [], isEmpty);
    });
    test('tệp nguồn biến mất giữa chừng: bỏ qua tệp đó, không ném', () async {
      final ok = await makeFile('ok.jpg', 3);
      final s = svc(_Raw([RawPick(name: 'gone.jpg', path: p.join(tmp.path, 'khong-co.jpg')), RawPick(name: 'ok.jpg', path: ok)]));
      expect((await s.pickImages()).map((f) => f.name), ['ok.jpg']);
    });
    test('từ chối quyền: PickerDeniedException đi thẳng lên, không tạo tệp', () async {
      final s = svc(_Raw(const [], error: const PickerDeniedException()));
      await expectLater(s.pickFile(), throwsA(isA<PickerDeniedException>()));
      await expectLater(s.pickImages(), throwsA(isA<PickerDeniedException>()));
    });
    test('chụp ảnh chưa hỗ trợ ở bản này: ném PickerUnsupportedException (không im lặng)', () async {
      await expectLater(svc(_Raw(const [])).takePhoto(), throwsA(isA<PickerUnsupportedException>()));
    });
  });

  group('FilePickerPlugin (phần bọc quanh plugin, plugin giả)', () {
    NativePick pick(String name, {String? path, List<int> bytes = const [1, 2, 3]}) => (name: name, path: path, bytes: () => Stream.value(bytes));
    FilePickerPlugin plugin(Future<List<NativePick>> Function() f) => FilePickerPlugin(native: ({required bool images, required bool multiple}) => f());

    test('có đường dẫn cục bộ: trả đúng tên và đường dẫn', () async {
      final r = await plugin(() async => [pick('a.pdf', path: '/tmp/a.pdf')]).pick(images: false, multiple: true);
      expect((r.single.name, r.single.path), ('a.pdf', '/tmp/a.pdf'));
    });
    test('chọn một tệp (multiple = false): chỉ lấy tệp đầu', () async {
      final r = await plugin(() async => [pick('a.pdf', path: '/tmp/a.pdf'), pick('b.pdf', path: '/tmp/b.pdf')]).pick(images: false, multiple: false);
      expect(r.map((e) => e.name), ['a.pdf']);
    });
    test('không có đường dẫn cục bộ: ghi luồng byte ra tệp tạm có đúng nội dung', () async {
      final r = (await plugin(() async => [pick('luong.bin', bytes: [9, 8, 7, 6])]).pick(images: false, multiple: false)).single;
      expect(File(r.path).readAsBytesSync(), [9, 8, 7, 6]);
      expect(p.basename(r.path), 'luong.bin');
    });
    test('hủy: danh sách rỗng', () async {
      expect(await plugin(() async => const []).pick(images: true, multiple: true), isEmpty);
    });
    test('lỗi quyền của nền tảng đổi thành PickerDeniedException; lỗi khác ném lại nguyên', () async {
      await expectLater(plugin(() async => throw PlatformException(code: 'read_external_storage_denied')).pick(images: true, multiple: true), throwsA(isA<PickerDeniedException>()));
      await expectLater(plugin(() async => throw PlatformException(code: 'permission_missing')).pick(images: false, multiple: false), throwsA(isA<PickerDeniedException>()));
      await expectLater(plugin(() async => throw PlatformException(code: 'unknown_error')).pick(images: false, multiple: false), throwsA(isA<PlatformException>()));
    });
    test('PickerUnsupportedException có chữ để ghi log', () => expect(const PickerUnsupportedException().toString(), 'PickerUnsupportedException'));
  });

  test('filePickerProvider ở release trả dịch vụ thật (không null, không phải bản giả); ngoài release vẫn là bản giả', () {
    final r = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true)]);
    addTearDown(r.dispose);
    expect(r.read(filePickerProvider), isA<LocalFilePickerService>());
    final d = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
    addTearDown(d.dispose);
    expect(d.read(filePickerProvider), isNot(isA<LocalFilePickerService>()));
    expect(d.read(filePickerProvider), isNotNull);
  });

  group('màn Tệp đính kèm với bộ chọn thật', () {
    Future<FakeAttachmentsRepository> pump(WidgetTester tester, FilePickerService picker) async {
      final repo = FakeAttachmentsRepository(seed: false);
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [attachmentsRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(_Owner.new), filePickerProvider.overrideWithValue(picker)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AttachmentsPage(noteId: 'n1')),
        ),
      ));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      return repo;
    }

    Future<void> tapAdd(WidgetTester tester, {Future<bool> Function()? until}) async {
      await tester.tap(find.byKey(const Key('att-add')));
      // Việc đọc/sao chép tệp là I/O thật gồm nhiều bước: xen kẽ chờ thật (ngoài đồng hồ giả) và dựng lại giao diện.
      await pumpUntil(tester, until ?? () async => true, rounds: 16, real: const Duration(milliseconds: 80), frame: const Duration(milliseconds: 100));
    }

    testWidgets('chọn xong tệp: tạo bản ghi đính kèm với đường dẫn trong kho', (tester) async {
      final src = await tester.runAsync(() => makeFile('Hop-dong.pdf', 2048));
      final repo = await pump(tester, svc(_Raw([RawPick(name: 'Hop-dong.pdf', path: src!)])));
      await tapAdd(tester, until: () async => (await repo.list('n1')).isNotEmpty);
      final list = await tester.runAsync(() => repo.list('n1'));
      expect(list, hasLength(1));
      expect((list!.single.name, list.single.sizeBytes), ('Hop-dong.pdf', 2048));
      expect(p.isWithin(store.path, list.single.localPath), isTrue);
    });

    testWidgets('quá giới hạn dung lượng: báo lý do, không tạo bản ghi', (tester) async {
      final src = await tester.runAsync(() => makeFile('lon.pdf', attachmentMaxBytes + 1));
      final repo = await pump(tester, svc(_Raw([RawPick(name: 'lon.pdf', path: src!)])));
      await tapAdd(tester, until: () async => find.textContaining('lon.pdf').evaluate().isNotEmpty);
      expect(await tester.runAsync(() => repo.list('n1')), isEmpty);
      expect(find.textContaining('lon.pdf'), findsWidgets);
    });

    testWidgets('hủy: không tạo bản ghi và không ném', (tester) async {
      final repo = await pump(tester, svc(_Raw(const [])));
      await tapAdd(tester);
      expect(await tester.runAsync(() => repo.list('n1')), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('từ chối quyền: không tạo bản ghi, không ném, hiện hướng dẫn cấp quyền', (tester) async {
      final repo = await pump(tester, svc(_Raw(const [], error: const PickerDeniedException())));
      await tapAdd(tester, until: () async => find.textContaining('Chưa được phép truy cập tệp').evaluate().isNotEmpty);
      expect(await tester.runAsync(() => repo.list('n1')), isEmpty);
      expect(tester.takeException(), isNull);
      expect(find.text('Chưa được phép truy cập tệp. Hãy cho phép trong Cài đặt của máy rồi thử lại.'), findsOneWidget);
    });
  });
}
