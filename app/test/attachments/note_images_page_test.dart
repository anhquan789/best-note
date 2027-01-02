import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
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

class _Photos implements FilePickerService {
  _Photos(this.files);
  final List<PickedFile> files;
  @override
  Future<PickedFile?> pickFile() async => null;
  @override
  Future<List<PickedFile>> pickImages() async => files;
  @override
  Future<PickedFile?> takePhoto() async => null;
}

late FakeAttachmentsRepository repo;
late FakeFilePicker picker;

/// Repository có sẵn ba ảnh và một tệp PDF (PDF không được hiện ở màn ảnh).
Future<FakeAttachmentsRepository> withImages({int n = 3}) async {
  final r = FakeAttachmentsRepository(seed: false);
  for (final name in ['bang-trang.jpg', 'hoa-don.png', 'mat-bang.jpg'].take(n)) {
    await r.add('n1', name: name, sizeBytes: 1000000);
  }
  await r.add('n1', name: 'Bao-gia.pdf', sizeBytes: 1000);
  return r;
}

/// SCR-NOTE-IMAGE: lưới ảnh của ghi chú, thêm từ thư viện/máy ảnh, quyền bị từ chối, xem toàn màn hình (phóng, trước/sau, xóa).
Future<void> pump(
  WidgetTester tester, {
  FakeAttachmentsRepository? repository,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  FilePickerService? pickerOverride,
  bool denied = false,
  bool noPicker = false,
  double scale = 1,
}) async {
  repo = repository ?? await withImages();
  picker = FakeFilePicker(denied: denied);
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      attachmentsRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      filePickerProvider.overrideWithValue(noPicker ? null : (pickerOverride ?? picker)),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      home: const Scaffold(body: NoteImagesPage(noteId: 'n1')),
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

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> openViewer(WidgetTester tester, String name) async {
  final id = (await repo.list('n1')).firstWhere((a) => a.name == name).id;
  await tapKey(tester, 'img-$id');
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tiêu đề, chỉ các ảnh (không có PDF), số ảnh và gợi ý chạm để phóng', (tester) async {
    await pump(tester);
    expect(find.text('Ảnh trong ghi chú'), findsOneWidget);
    expect(find.text('3 ảnh'), findsOneWidget);
    for (final n in ['bang-trang.jpg', 'hoa-don.png', 'mat-bang.jpg']) {
      expect(find.text(n), findsOneWidget, reason: n);
    }
    expect(find.text('Bao-gia.pdf'), findsNothing);
    expect(find.text('Chạm ảnh để xem toàn màn hình · nhấn đúp hoặc chụm hai ngón để phóng.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Thư viện: thêm ảnh đã chọn, đếm tăng', (tester) async {
    await pump(tester);
    await tapKey(tester, 'img-lib');
    expect(find.text('bang-trang (2).jpg'), findsOneWidget, reason: 'trùng tên thì đổi tên');
    expect(find.text('4 ảnh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Chụp ảnh: thêm ảnh mới tên IMG_…', (tester) async {
    await pump(tester);
    await tapKey(tester, 'img-cam');
    expect(find.textContaining('IMG_'), findsOneWidget);
    expect(find.text('4 ảnh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ảnh không hợp lệ (quá cỡ): báo lỗi, không thêm', (tester) async {
    await pump(tester, pickerOverride: _Photos([PickedFile(name: 'lon.jpg', sizeBytes: attachmentMaxBytes + 1)]));
    await tapKey(tester, 'img-lib');
    expect(find.text('Tệp “lon.jpg” quá lớn: tối đa 25 MB mỗi tệp.'), findsOneWidget);
    expect(find.text('3 ảnh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('tệp chọn từ thư viện không phải ảnh bị từ chối ở màn ảnh', (tester) async {
    await pump(tester, pickerOverride: _Photos(const [PickedFile(name: 'bao-cao.pdf', sizeBytes: 100)]));
    await tapKey(tester, 'img-lib');
    expect(find.text('Chỉ thêm được ảnh ở đây: “bao-cao.pdf” không phải ảnh.'), findsOneWidget);
    expect(find.text('3 ảnh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('từ chối quyền: hộp thoại giải thích, ghi chú còn nguyên; Để sau đóng hộp thoại', (tester) async {
    await pump(tester, denied: true);
    await tapKey(tester, 'img-lib');
    expect(find.text('Cần quyền truy cập máy ảnh và ảnh'), findsOneWidget);
    expect(find.textContaining('ghi chú của bạn vẫn nguyên'), findsOneWidget);
    expect(find.text('3 ảnh'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(find.text('Cần quyền truy cập máy ảnh và ảnh'), findsNothing);
    await unmount(tester);
  });

  testWidgets('máy ảnh cũng báo hộp thoại khi bị từ chối quyền', (tester) async {
    await pump(tester, denied: true);
    await tapKey(tester, 'img-cam');
    expect(find.text('Cần quyền truy cập máy ảnh và ảnh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('release chưa có bộ chọn: báo chưa khả dụng', (tester) async {
    await pump(tester, noPicker: true);
    await tapKey(tester, 'img-lib');
    expect(find.text('Chọn ảnh chưa khả dụng trên bản này.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('rỗng: giải thích và hai nút thêm', (tester) async {
    await pump(tester, repository: FakeAttachmentsRepository(seed: false));
    expect(find.text('Chưa có ảnh nào'), findsOneWidget);
    expect(find.byKey(const Key('img-lib')), findsOneWidget);
    expect(find.byKey(const Key('img-cam')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lỗi đọc: thông báo và Thử lại', (tester) async {
    await pump(tester, repository: _Broken());
    expect(find.text('Chưa tải được ảnh'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ngoại tuyến: biểu ngữ nói ảnh hiện trên máy bạn', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — ảnh hiện trên máy bạn, người khác thấy sau khi tải lên'), findsOneWidget);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: xem được ảnh, không có nút thêm; có giải thích', (tester) async {
      await pump(tester, role: r);
      expect(find.byKey(const Key('img-lib')), findsNothing);
      expect(find.byKey(const Key('img-cam')), findsNothing);
      expect(find.text('bang-trang.jpg'), findsOneWidget);
      expect(find.text('Bạn chỉ có quyền xem: xem được ảnh nhưng không thêm hay xóa.'), findsOneWidget);
      await unmount(tester);
    });
  }

  group('xem toàn màn hình', () {
    testWidgets('chạm ảnh mở trình xem: tên, vị trí 1/3, phóng 100%', (tester) async {
      await pump(tester);
      await openViewer(tester, 'bang-trang.jpg');
      expect(find.byKey(const Key('iv')), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      expect(find.byKey(const Key('iv-zoom')), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('phóng to theo bậc 100 → 150 → 200 → 300 và thu nhỏ về 100 (không dưới 100)', (tester) async {
      await pump(tester);
      await openViewer(tester, 'bang-trang.jpg');
      for (final z in ['150%', '200%', '300%', '300%']) {
        await tapKey(tester, 'iv-zin');
        expect(find.text(z), findsOneWidget);
      }
      for (final z in ['200%', '150%', '100%', '100%']) {
        await tapKey(tester, 'iv-zout');
        expect(find.text(z), findsOneWidget);
      }
      await unmount(tester);
    });

    testWidgets('trước/sau: đổi ảnh, đặt lại phóng; nút bị khóa ở hai đầu', (tester) async {
      await pump(tester);
      await openViewer(tester, 'bang-trang.jpg');
      await tapKey(tester, 'iv-zin');
      await tapKey(tester, 'iv-next');
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget, reason: 'sang ảnh khác thì về 100%');
      await tapKey(tester, 'iv-next');
      expect(find.text('3/3'), findsOneWidget);
      await tapKey(tester, 'iv-next');
      expect(find.text('3/3'), findsOneWidget, reason: 'hết ảnh thì ở lại');
      await tapKey(tester, 'iv-prev');
      expect(find.text('2/3'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('đóng quay về lưới', (tester) async {
      await pump(tester);
      await openViewer(tester, 'bang-trang.jpg');
      await tapKey(tester, 'iv-close');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('iv')), findsNothing);
      expect(find.text('3 ảnh'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('xóa ảnh khỏi ghi chú: sang ảnh kế, đếm giảm, báo "Đã xóa ảnh khỏi ghi chú"', (tester) async {
      await pump(tester);
      await openViewer(tester, 'bang-trang.jpg');
      await tapKey(tester, 'iv-del');
      expect(find.byKey(const Key('iv')), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('Đã xóa ảnh khỏi ghi chú'), findsOneWidget);
      expect((await repo.list('n1')).where((a) => isImageName(a.name)).length, 2);
      await unmount(tester);
    });

    testWidgets('xóa ảnh cuối cùng: trình xem đóng, màn ảnh rỗng', (tester) async {
      await pump(tester, repository: await withImages(n: 1));
      await openViewer(tester, 'bang-trang.jpg');
      await tapKey(tester, 'iv-del');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('iv')), findsNothing);
      expect(find.text('Chưa có ảnh nào'), findsOneWidget);
      await unmount(tester);
    });

    for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
      testWidgets('${r.name}: xem và phóng được nhưng không có nút xóa', (tester) async {
        await pump(tester, role: r);
        await openViewer(tester, 'bang-trang.jpg');
        expect(find.byKey(const Key('iv-del')), findsNothing);
        await tapKey(tester, 'iv-zin');
        expect(find.text('150%'), findsOneWidget);
        await unmount(tester);
      });
    }

    testWidgets('ở 200% không tràn (trình xem)', (tester) async {
      await pump(tester, scale: 2);
      await openViewer(tester, 'bang-trang.jpg');
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });

  testWidgets('ở 200% không tràn (lưới, rỗng, lỗi, chỉ xem, ngoại tuyến)', (tester) async {
    await pump(tester, scale: 2, offline: true);
    expect(tester.takeException(), isNull);
    await pump(tester, scale: 2, repository: FakeAttachmentsRepository(seed: false));
    expect(tester.takeException(), isNull);
    await pump(tester, scale: 2, repository: _Broken());
    expect(tester.takeException(), isNull);
    await pump(tester, scale: 2, role: WorkspaceRole.viewer);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
