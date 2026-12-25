import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Broken extends FakeAttachmentsRepository {
  _Broken() : super(seed: false);
  @override
  Future<List<NoteAttachment>> list(String noteId) async => throw StateError('lỗi đọc');
}

/// Bộ chọn trả đúng một tệp định sẵn.
class _One implements FilePickerService {
  _One(this.file);
  final PickedFile? file;
  @override
  Future<PickedFile?> pickFile() async => file;
  @override
  Future<List<PickedFile>> pickImages() async => const [];
  @override
  Future<PickedFile?> takePhoto() async => null;
}

/// Bộ chọn trả lần lượt các tệp định sẵn.
class _Seq implements FilePickerService {
  _Seq(this.files);
  final List<PickedFile> files;
  var _i = 0;
  @override
  Future<PickedFile?> pickFile() async => files[_i++ % files.length];
  @override
  Future<List<PickedFile>> pickImages() async => const [];
  @override
  Future<PickedFile?> takePhoto() async => null;
}

late FakeAttachmentsRepository repo;

/// SCR-NOTE-ATTACH: danh sách tệp đính kèm, thêm (kiểm cỡ/loại/tên), thất bại + thử lại, gỡ, theo vai trò, ngoại tuyến.
Future<void> pump(
  WidgetTester tester, {
  FakeAttachmentsRepository? repository,
  bool seed = true,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  FilePickerService? picker,
  bool noPicker = false,
  double scale = 1,
}) async {
  repo = repository ?? FakeAttachmentsRepository(seed: seed);
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      attachmentsRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      filePickerProvider.overrideWithValue(noPicker ? null : (picker ?? FakeFilePicker())),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      home: const Scaffold(body: AttachmentsPage(noteId: 'n1')),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> tapAdd(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('att-add')));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tiêu đề, số tệp + tổng dung lượng, từng tệp kèm cỡ và người thêm', (tester) async {
    await pump(tester);
    expect(find.text('Tệp đính kèm'), findsWidgets);
    expect(find.text('2 tệp · 2,6 MB'), findsOneWidget);
    expect(find.text('Bao-gia-Kuma.pdf'), findsOneWidget);
    expect(find.text('議事録_10月.docx'), findsOneWidget);
    expect(find.textContaining('Linh Trần'), findsOneWidget);
    expect(find.text('Tối đa 25 MB mỗi tệp · PDF, Word, Excel, PowerPoint, ảnh, văn bản.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('thêm tệp: hiện ngay với trạng thái chờ mạng, đếm tăng', (tester) async {
    await pump(tester);
    await tapAdd(tester);
    expect(find.text('Ke-hoach-Q4.xlsx'), findsOneWidget);
    expect(find.textContaining('Chờ mạng để tải lên'), findsOneWidget);
    expect(find.text('3 tệp · 3,7 MB'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('loại không hỗ trợ: báo rõ, không thêm', (tester) async {
    await pump(tester, picker: _One(const PickedFile(name: 'installer.exe', sizeBytes: 100)));
    await tapAdd(tester);
    expect(find.text('Loại tệp “installer.exe” chưa được hỗ trợ. Hãy chọn PDF, Word, Excel, PowerPoint, ảnh hoặc văn bản.'), findsOneWidget);
    expect(find.text('2 tệp · 2,6 MB'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('quá cỡ, tệp rỗng, tên sai: mỗi lỗi một câu riêng', (tester) async {
    await pump(tester, picker: _One(PickedFile(name: 'Hop-dong.pdf', sizeBytes: attachmentMaxBytes + 1)));
    await tapAdd(tester);
    expect(find.text('Tệp “Hop-dong.pdf” quá lớn: tối đa 25 MB mỗi tệp.'), findsOneWidget);
    await pump(tester, picker: _One(const PickedFile(name: 'trong.pdf', sizeBytes: 0)));
    await tapAdd(tester);
    expect(find.text('Tệp “trong.pdf” đang trống (0 byte).'), findsOneWidget);
    await pump(tester, picker: _One(const PickedFile(name: 'a:b.pdf', sizeBytes: 10)));
    await tapAdd(tester);
    expect(find.text('Tên tệp không hợp lệ. Đổi tên rồi thử lại.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('thêm thành công sau lỗi thì xóa thông báo lỗi', (tester) async {
    await pump(tester, picker: _Seq(const [PickedFile(name: 'installer.exe', sizeBytes: 100), PickedFile(name: 'Ke-hoach.xlsx', sizeBytes: 1000)]));
    await tapAdd(tester);
    expect(find.textContaining('chưa được hỗ trợ'), findsOneWidget);
    await tapAdd(tester);
    expect(find.textContaining('chưa được hỗ trợ'), findsNothing);
    expect(find.text('Ke-hoach.xlsx'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('người dùng hủy chọn: không đổi gì, không báo lỗi', (tester) async {
    await pump(tester, picker: _One(null));
    await tapAdd(tester);
    expect(find.text('2 tệp · 2,6 MB'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('release chưa có bộ chọn: báo "chưa khả dụng", không dùng bản giả âm thầm', (tester) async {
    await pump(tester, noPicker: true);
    await tapAdd(tester);
    expect(find.text('Chọn tệp chưa khả dụng trên bản này.'), findsOneWidget);
    expect(find.text('2 tệp · 2,6 MB'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('gỡ tệp: biến mất, đếm giảm', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('att-rm-a1')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bao-gia-Kuma.pdf'), findsNothing);
    expect(find.text('1 tệp · 180,0 KB'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('tệp thất bại: báo lỗi không ảnh hưởng ghi chú, Thử lại đưa về chờ mạng', (tester) async {
    final r = FakeAttachmentsRepository(seed: false);
    final a = await r.add('n1', name: 'Hop-dong-scan.pdf', sizeBytes: 9017753);
    await r.markFailed(a.id);
    await pump(tester, repository: r);
    expect(find.textContaining('Tải lên thất bại'), findsOneWidget);
    expect(find.textContaining('ghi chú không bị ảnh hưởng'), findsOneWidget);
    await tester.tap(find.byKey(Key('att-retry-${a.id}')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Tải lên thất bại'), findsNothing);
    expect(find.textContaining('Chờ mạng để tải lên'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('rỗng: giải thích và nút Thêm tệp', (tester) async {
    await pump(tester, seed: false);
    expect(find.text('Chưa có tệp đính kèm'), findsOneWidget);
    expect(find.byKey(const Key('att-empty-add')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lỗi đọc: thông báo và Thử lại tải lại', (tester) async {
    await pump(tester, repository: _Broken());
    expect(find.text('Chưa tải được tệp đính kèm'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ngoại tuyến: biểu ngữ nói tệp mới xếp hàng', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — tệp mới xếp hàng, tự tải lên khi có mạng'), findsOneWidget);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: xem được nhưng không có nút thêm/gỡ/thử lại; có giải thích', (tester) async {
      final rp = FakeAttachmentsRepository(seed: true);
      final f = await rp.add('n1', name: 'x.pdf', sizeBytes: 10);
      await rp.markFailed(f.id);
      await pump(tester, repository: rp, role: r);
      expect(find.byKey(const Key('att-add')), findsNothing);
      expect(find.byKey(const Key('att-rm-a1')), findsNothing);
      expect(find.byKey(Key('att-retry-${f.id}')), findsNothing);
      expect(find.text('Bao-gia-Kuma.pdf'), findsOneWidget);
      expect(find.text('Bạn chỉ có quyền xem: xem được tệp, không thêm hay gỡ.'), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('rỗng + chỉ xem: không có nút thêm', (tester) async {
    await pump(tester, seed: false, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('att-empty-add')), findsNothing);
    expect(find.text('Chưa có tệp đính kèm'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (đầy đủ, thất bại, rỗng, lỗi, chỉ xem)', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    final r = FakeAttachmentsRepository(seed: true);
    final a = await r.add('n1', name: 'Hop-dong-scan-rat-dai-ten-de-kiem-tra-tran-chu.pdf', sizeBytes: 9017753);
    await r.markFailed(a.id);
    await pump(tester, repository: r, scale: 2, offline: true);
    expect(tester.takeException(), isNull);
    await pump(tester, seed: false, scale: 2);
    expect(tester.takeException(), isNull);
    await pump(tester, repository: _Broken(), scale: 2);
    expect(tester.takeException(), isNull);
    await pump(tester, scale: 2, role: WorkspaceRole.viewer);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
