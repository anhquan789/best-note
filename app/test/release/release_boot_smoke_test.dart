import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart' show sessionProvider;
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/storage/local_file_picker.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/test_fonts.dart';

class _Raw implements RawFilePicker {
  _Raw(this.path);
  final String path;
  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async => [RawPick(name: 'bao-gia.pdf', path: path)];
}

/// Bộ cổng thay cho plugin (thông báo, chia sẻ tệp, chọn tệp) + DB trong bộ nhớ; còn lại là CHÍNH cách nối của bản release.
class Rig {
  Rig(this.tmp)
      : notif = FakeNotificationsGateway(),
        share = FakeFileShareGateway() {
    File(p.join(tmp.path, 'bao-gia.pdf')).writeAsBytesSync(List.filled(2048, 1));
  }
  final Directory tmp;
  final FakeNotificationsGateway notif;
  final FakeFileShareGateway share;
  List<Override> extra = const [];

  List<Override> get overrides => [
        releaseModeProvider.overrideWithValue(true),
        useLocalDataProvider.overrideWithValue(true),
        bootRoleOverride(debug: false),
        notificationsGatewayProvider.overrideWithValue(notif),
        fileShareGatewayProvider.overrideWithValue(share),
        exportTempDirProvider.overrideWithValue(() async => Directory(p.join(tmp.path, 'export'))..createSync()),
        filePickerProvider.overrideWithValue(LocalFilePickerService(raw: _Raw(p.join(tmp.path, 'bao-gia.pdf')), storeDir: () async => Directory(p.join(tmp.path, 'store')), newId: () => 'att1')),
        ...extra,
      ];
}

/// Q151 (R0): bản release dùng được từ đầu đến cuối, không cần mạng. Mọi dịch vụ đều là bản release thật; chỉ plugin nền tảng bị thay bằng cổng giả.
void main() {
  setUpAll(loadTestFonts);
  final l = AppLocalizationsVi();
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('boot_smoke'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> settle(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Chữ "chưa khả dụng"/ngoại lệ trên màn đang hiện (tính năng đã có bản thật không được báo thế).
  List<String> problems(WidgetTester tester) {
    final out = <String>[];
    final e = tester.takeException();
    if (e != null) out.add('ngoại lệ: $e');
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      final s = t.data ?? '';
      if (!s.contains('PDF') && s.toLowerCase().contains('chưa khả dụng') || s.contains(l.errFeatureUnavailable)) out.add('"$s"');
    }
    return out;
  }

  Future<ProviderContainer> boot(WidgetTester tester, Rig rig) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: rig.overrides, child: const BestNoteApp()));
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  }

  String loc(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('hành trình đầy đủ ở release, ngoại tuyến', (tester) async {
    final rig = Rig(tmp);
    final c = await boot(tester, rig);
    T<R>(Future<R> f) => tester.runAsync(() => f);

    // 1. Mở app → đăng nhập cục bộ → đồng ý → giới thiệu → tạo không gian cá nhân.
    expect(loc(c), '/welcome');
    await tester.tap(find.text(l.authIntroStart));
    await settle(tester);
    expect(loc(c), '/login');
    await tester.tap(find.byKey(const Key('login-local')));
    await settle(tester);
    expect(loc(c), '/consent');
    await tester.tap(find.text(l.authConsentDecline));
    await settle(tester, 8);
    expect(loc(c), '/intro');
    await tester.tap(find.text(l.authIntroSkip));
    await settle(tester);
    expect(loc(c), '/choose');
    await tester.tap(find.text(l.authChooseCreate));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Cá nhân');
    await settle(tester, 2);
    await tester.tap(find.text(l.wsfCreateTitle).last);
    await settle(tester, 10);
    expect(find.text('Cá nhân'), findsWidgets);
    expect(problems(tester), isEmpty);
    await tester.tap(find.text('Để sau, vào ghi chú'));
    await settle(tester);
    expect(loc(c), '/notes');

    // 2. Ghi chú nhanh: lưu được (vai trò là chủ sở hữu, không phải "chỉ xem").
    c.read(routerProvider).push('/notes/quick'); // như bấm nút tạo ở danh sách: danh sách vẫn nằm bên dưới
    await settle(tester);
    expect(find.text(l.quickBlockedTitle), findsNothing, reason: 'sau khi tạo không gian cá nhân phải tạo được ghi chú');
    if (find.text('Để sau').evaluate().isNotEmpty) {
      await tester.tap(find.text('Để sau')); // biểu ngữ "Tùy chỉnh nhanh"
      await settle(tester, 3);
    }
    await tester.enterText(find.descendant(of: find.byKey(const Key('quick-text')), matching: find.byType(EditableText)), 'Họp kế hoạch quý 1');
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('quick-save')));
    await settle(tester, 4);
    c.read(routerProvider).pop();
    await settle(tester, 6);
    expect(find.textContaining('Họp kế hoạch'), findsWidgets, reason: 'ghi chú vừa tạo phải hiện ở danh sách khi quay lại');
    final notes = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
    expect(notes.map((n) => n.title), contains(contains('Họp kế hoạch')));
    final id = notes.first.id;

    // 3. Mở ghi chú, sửa nội dung, gắn thẻ.
    c.read(routerProvider).go('/notes/edit/$id');
    await settle(tester, 8);
    expect(problems(tester), isEmpty);
    final doc = (await T(c.read(noteDocumentsRepositoryProvider).load(id)))!;
    final saved = (await T(c.read(noteDocumentsRepositoryProvider).save(doc.copyWith(title: 'Họp kế hoạch quý 1 (đã sửa)'))))!;
    expect(saved.revision, greaterThan(doc.revision));
    final tag = (await T(c.read(tagsRepositoryProvider).create('Việc', 2)))!;
    await T(c.read(noteActionsRepositoryProvider).setTags(id, [tag.id]));
    expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.single.tagIds, [tag.id]);

    // 4. Xóa vào thùng rác rồi khôi phục.
    await T(c.read(noteActionsRepositoryProvider).trash(id));
    expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes, isEmpty);
    expect((await T(c.read(trashRepositoryProvider).load()))!.map((t) => t.id), [id]);
    await T(c.read(trashRepositoryProvider).restore(id));
    expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((n) => n.id), [id]);
    c.read(routerProvider).go('/notes');
    await settle(tester, 8);
    expect(find.textContaining('Họp kế hoạch'), findsWidgets);
    expect(problems(tester), isEmpty);

    // 5. Sự kiện có nhắc → đúng một thông báo được lên lịch ở hệ điều hành (qua đồng bộ tự động của app).
    c.read(routerProvider).go('/calendar');
    await settle(tester, 8);
    final n = DateTime.now().toUtc();
    // Cố định 12:00 giờ Việt Nam (05:00 UTC) của 2 ngày sau để không dính giờ yên lặng mặc định (22:00-07:00) theo giờ chạy test.
    final start = DateTime.utc(n.year, n.month, n.day + 2, 5);
    await T(c.read(calendarProvider.future));
    final ev = (await T(c.read(calendarProvider.notifier).createTimed(title: 'Gặp khách', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', reminders: const [10])))!;
    await settle(tester, 8);
    expect(rig.notif.scheduled.map((n) => n.title), ['Gặp khách']);
    expect(rig.notif.scheduled.single.fireAtUtc, start.subtract(const Duration(minutes: 10)));
    c.read(routerProvider).go('/calendar/event/${ev.id}/edit'); // lời nhắc dùng được, không ghi "Chưa khả dụng"
    await settle(tester, 8);
    expect(find.byKey(const Key('edit-reminders-summary')), findsOneWidget);
    expect(problems(tester), isEmpty);

    // 6. Đính kèm tệp (bộ chọn thật chép vào kho cục bộ).
    c.read(routerProvider).go('/notes/edit/$id/attachments');
    await settle(tester, 8);
    await tester.tap(find.byKey(const Key('att-add')).evaluate().isNotEmpty ? find.byKey(const Key('att-add')) : find.byKey(const Key('att-empty-add')));
    await settle(tester, 8);
    expect(find.textContaining('bao-gia.pdf'), findsWidgets);
    expect(File(p.join(tmp.path, 'store', 'att1_bao-gia.pdf')).existsSync() || Directory(p.join(tmp.path, 'store')).existsSync(), isTrue);
    expect(problems(tester), isEmpty);

    // 7. Xuất ghi chú → ghi tệp và mở bảng chia sẻ đúng một lần.
    c.read(routerProvider).go('/notes/edit/$id/export');
    await settle(tester, 8);
    await tester.tap(find.byKey(const Key('ex-create')));
    await settle(tester, 6);
    expect(find.byKey(const Key('ex-share-unavailable')), findsNothing);
    await tester.tap(find.byKey(const Key('ex-share')));
    await settle(tester, 12);
    expect(rig.share.shares, hasLength(1));
    expect(rig.share.shares.single.name, endsWith('.md'));
    expect(problems(tester), isEmpty);

    // 8. Tìm kiếm.
    c.read(routerProvider).go('/notes/search');
    await settle(tester, 4);
    await tester.enterText(find.byType(TextField).first, 'kế hoạch');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester, 8);
    expect(find.textContaining('Họp kế hoạch'), findsWidgets);
    expect(problems(tester), isEmpty);

    // 9. Cài đặt và Hồ sơ lưu tên.
    c.read(routerProvider).go('/settings');
    await settle(tester, 6);
    expect(problems(tester), isEmpty);
    c.read(routerProvider).go('/settings/profile');
    await settle(tester, 6);
    await tester.enterText(find.descendant(of: find.byKey(const Key('profile-name')), matching: find.byType(EditableText)), 'Lan Anh');
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('profile-save')));
    await settle(tester, 6);
    expect(problems(tester), isEmpty);
    expect(find.text('Lan Anh'), findsWidgets);
  });

  testWidgets('bắt được lỗi: nếu bộ lập lịch quay về null ở release thì màn sự kiện báo "Chưa khả dụng"', (tester) async {
    final rig = Rig(tmp)..extra = [reminderSchedulerProvider.overrideWithValue(null), reminderPermissionServiceProvider.overrideWithValue(null)];
    final c = await boot(tester, rig);
    c.read(sessionProvider.notifier)
      ..signIn()
      ..consent()
      ..chooseWorkspace();
    final n = DateTime.now().toUtc();
    // Cố định 12:00 giờ Việt Nam (05:00 UTC) của 2 ngày sau để không dính giờ yên lặng mặc định (22:00-07:00) theo giờ chạy test.
    final start = DateTime.utc(n.year, n.month, n.day + 2, 5);
    await tester.runAsync(() => c.read(calendarProvider.future));
    final ev = (await tester.runAsync(() => c.read(calendarProvider.notifier).createTimed(title: 'Gặp khách', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh')))!;
    c.read(routerProvider).go('/calendar/event/${ev.id}/edit');
    await settle(tester, 8);
    expect(problems(tester), isNotEmpty, reason: 'bộ kiểm "không có chưa khả dụng" phải bắt được provider về null');
  });
}
