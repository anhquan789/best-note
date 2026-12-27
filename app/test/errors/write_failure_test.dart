import 'package:best_note/core/error/global_errors.dart';
import 'package:best_note/core/error/write_failure.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/errors/crash_reporter.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/write_failure_provider.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q356: kho Drift không bọc lỗi, màn chỉ bắt lỗi theo loại: hết chỗ hay tệp hỏng lúc ghi phải vẫn được báo.
final _full = Exception('SqliteException(13): database or disk is full');

class _Recorder implements CrashReporter {
  final recorded = <ErrorSource>[];
  @override
  void record(ErrorSource source, Object error, StackTrace? stack) => recorded.add(source);
}

class _BrokenTemplates extends FakeTemplatesRepository {
  @override
  Future<void> delete(String id) async => throw _full;
}

void main() {
  test('nhận ra lỗi ghi vào máy; lỗi khác thì không', () {
    expect(isWriteFailure(_full), isTrue);
    expect(isWriteFailure(Exception('DriftRemoteException: SqliteException(8): readonly database')), isTrue);
    expect(isWriteFailure(const FileSystemException('No space left on device')), isTrue);
    expect(isWriteFailure(StateError('x')), isFalse);
  });

  test('lỗi ghi không ai bắt: vẫn vào nhật ký và được báo; lỗi khung giao diện và lỗi khác không báo', () {
    final inner = _Recorder();
    final told = <Object>[];
    final r = AnnouncingReporter(inner, told.add);
    r.record(ErrorSource.zone, _full, null);
    r.record(ErrorSource.platform, _full, null);
    r.record(ErrorSource.flutter, _full, null);
    r.record(ErrorSource.zone, StateError('x'), null);
    expect(inner.recorded, hasLength(4));
    expect(told, [_full, _full]);
  });

  test('báo hỏng mà trình báo ném lỗi thì không lan ra ngoài', () {
    final r = AnnouncingReporter(_Recorder(), (_) => throw StateError('đã hủy'));
    expect(() => r.record(ErrorSource.zone, _full, null), returnsNormally);
  });

  test('thao tác thật trong vùng bảo vệ: xóa mẫu mà máy hết chỗ thì được báo', () async {
    final told = <Object>[];
    final c = ProviderContainer(overrides: [templatesRepositoryProvider.overrideWithValue(_BrokenTemplates())]);
    addTearDown(c.dispose);
    c.listen(templatesProvider, (_, _) {});
    final list = await c.read(templatesProvider.future);
    await runGuarded(AnnouncingReporter(_Recorder(), told.add), () async {
      c.read(templatesProvider.notifier).delete(list.firstWhere((t) => t.custom).id); // như nút bấm: không ai chờ
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    expect(told, hasLength(1));
  });

  for (final (error, key) in [(_full, 'full'), (Exception('SqliteException(8)'), 'other')]) {
    testWidgets('người dùng thấy câu báo ($key)', (tester) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(locale: Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: WorkspaceNoticeHost(child: Scaffold(body: Text('x')))),
      ));
      c.read(writeFailureProvider.notifier).report(error);
      await tester.pump();
      final l = lookupAppLocalizations(const Locale('vi'));
      expect(find.text(key == 'full' ? l.dbFailFull : l.dbWriteFailed), findsOneWidget);
    });
  }
}
