import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart'
    show releaseModeProvider;
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Chủ dự án chạy `flutter run --flavor staging` (debug) nhưng mọi repository là bản giả trong bộ nhớ nên không lưu, không đồng bộ.
/// Dev và staging phải dùng dữ liệu thật (Drift + outbox + đồng bộ) kể cả ở debug; chỉ cờ rõ ràng FAKE_DATA mới đổi về bản giả.
void main() {
  group('realDataFor: khi nào dùng dữ liệu thật', () {
    test('dev và staging ở debug: THẬT', () {
      expect(realDataFor(AppEnv.dev, release: false, fakeData: false), true);
      expect(
        realDataFor(AppEnv.staging, release: false, fakeData: false),
        true,
      );
    });

    test('FAKE_DATA=true ở dev/staging debug: bản giả (cờ rõ ràng)', () {
      expect(realDataFor(AppEnv.dev, release: false, fakeData: true), false);
      expect(
        realDataFor(AppEnv.staging, release: false, fakeData: true),
        false,
      );
    });

    test('prod ở debug giữ nguyên hành vi cũ: bản giả', () {
      expect(realDataFor(AppEnv.prod, release: false, fakeData: false), false);
    });

    test('release luôn thật, kể cả prod và kể cả khi lỡ đặt FAKE_DATA', () {
      for (final e in [AppEnv.dev, AppEnv.staging, AppEnv.prod]) {
        expect(realDataFor(e, release: true, fakeData: false), true);
        expect(realDataFor(e, release: true, fakeData: true), true);
      }
    });
  });

  group('dataModeOverrides: nối vào bootstrap', () {
    test('staging debug: repository thật và DB lưu trên đĩa (khởi động lại vẫn còn)', () {
      final c = ProviderContainer(
        overrides: dataModeOverrides(
          AppEnv.staging,
          release: false,
          fakeData: false,
        ),
      );
      addTearDown(c.dispose);
      expect(c.read(useLocalDataProvider), true);
      expect(c.read(dbOnDiskProvider), true);
      expect(
        c.read(releaseModeProvider),
        true,
        reason: 'cổng chưa có bản thật báo "chưa khả dụng", không còn dữ liệu mẫu (Studio Hoa Mai...)',
      );
    });

    test('prod debug: bản giả, DB trong bộ nhớ', () {
      final c = ProviderContainer(
        overrides: dataModeOverrides(
          AppEnv.prod,
          release: false,
          fakeData: false,
        ),
      );
      addTearDown(c.dispose);
      expect(c.read(useLocalDataProvider), false);
      expect(c.read(dbOnDiskProvider), false);
      expect(c.read(releaseModeProvider), false);
    });

    test('mặc định (test, không qua bootstrap): vẫn bản giả như trước nên test cũ không đổi', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(useLocalDataProvider), false);
      expect(c.read(dbOnDiskProvider), false);
    });
  });

  test('staging debug: tạo việc ghi vào Drift VÀ xếp vào outbox (không còn bản giả không lưu)', () async {
    final c = ProviderContainer(
      overrides: [
        // như bootstrap nhưng DB trong bộ nhớ (test không chạm đĩa)
        useLocalDataProvider.overrideWithValue(realDataFor(AppEnv.staging, release: false, fakeData: false)),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(tasksRepositoryProvider), isA<DriftTasksRepository>());
    expect(c.read(notesRepositoryProvider), isA<DriftNotesRepository>());
    await c
        .read(tasksRepositoryProvider)
        .create(
          DayTask.dated(
            id: 't1',
            title: 'Việc thật',
            dueDate: DateTime.utc(2026, 12, 19),
          ),
        );
    final counts = await c.read(appDatabaseProvider).outbox.counts();
    expect(
      counts.pending,
      greaterThanOrEqualTo(1),
      reason: 'outbox có thao tác chờ đồng bộ',
    );
  });
}
