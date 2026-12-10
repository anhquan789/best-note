import 'dart:ui';

import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/models/builtin_templates.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoTeam implements TemplatesRepository {
  @override
  Future<List<NoteTemplate>> load() async => const [];
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) => throw UnimplementedError();
  @override
  Future<void> rename(String id, String name) => throw UnimplementedError();
  @override
  Future<void> delete(String id) => throw UnimplementedError();
  @override
  Future<void> restore(NoteTemplate t, {required int index}) => throw UnimplementedError();
}

final _viet = RegExp(r'[À-ỹ]');

/// Q61 lát 2: bốn mẫu có sẵn lấy chữ từ ARB theo ngôn ngữ đang chọn. Khối của mẫu được chép vào ghi chú và LƯU, nên chữ chốt lúc dùng mẫu.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('cấu trúc giống hệt ở ba ngôn ngữ (id, biểu tượng, màu, loại và số khối); chữ khác nhau', () {
    final v = builtInTemplatesFor(vi), e = builtInTemplatesFor(en), j = builtInTemplatesFor(ja);
    expect(v.map((t) => t.id), ['meeting', 'retro', 'todo', 'minutes']);
    for (var i = 0; i < v.length; i++) {
      for (final o in [e[i], j[i]]) {
        expect((o.id, o.icon, o.colorIndex, o.custom), (v[i].id, v[i].icon, v[i].colorIndex, v[i].custom));
        expect(o.blocks.map((b) => b.kind).toList(), v[i].blocks.map((b) => b.kind).toList(), reason: 'khối của ${v[i].id} phải cùng loại và số lượng');
        if (v[i].id != 'retro') expect(o.name, isNot(v[i].name), reason: 'tên mẫu retro viết giống nhau ở vi/en');
        expect(o.description, isNot(v[i].description));
      }
    }
    expect(v.first.name, 'Họp', reason: 'tiếng Việt giữ nguyên bản gốc');
    expect((e.first.name, j.first.name), ('Meeting', '会議'));
  });

  test('mẫu en/ja không còn chữ có dấu tiếng Việt (kể cả nội dung khối)', () {
    for (final l in [en, ja]) {
      for (final t in builtInTemplatesFor(l)) {
        final all = [t.name, t.description, ...t.blocks.map((b) => b.text)];
        for (final s in all) {
          expect(_viet.hasMatch(s), isFalse, reason: '${l.localeName}/${t.id}: "$s"');
        }
      }
    }
  });

  test('mẫu có sẵn mặc định (builtInTemplates) là bản tiếng Việt, đủ 4 mẫu', () {
    expect(builtInTemplates, hasLength(4));
    expect(builtInTemplates.first.blocks.first.text, 'Họp: [Chủ đề]');
  });

  test('TemplatesNotifier ghép mẫu có sẵn theo ngôn ngữ đang chọn và đổi theo khi đổi ngôn ngữ', () async {
    final c = ProviderContainer(overrides: [
      templatesRepositoryProvider.overrideWithValue(_NoTeam()),
      effectiveLocaleProvider.overrideWith((ref) => ref.watch(_testLocale)),
    ]);
    addTearDown(c.dispose);
    expect((await c.read(templatesProvider.future)).first.name, 'Họp');
    c.read(_testLocale.notifier).set(const Locale('ja'));
    expect((await c.read(templatesProvider.future)).map((t) => t.name).toList(), ['会議', 'レトロスペクティブ', 'やることリスト', '議事録']);
    c.read(_testLocale.notifier).set(const Locale('en'));
    final list = await c.read(templatesProvider.future);
    expect(list.map((t) => t.name).toList(), ['Meeting', 'Retro', 'To-do list', 'Meeting minutes']);
    expect(list.first.blocks.first.text, 'Meeting: [Topic]');
  });
}

class _LocaleBox extends Notifier<Locale> {
  @override
  Locale build() => const Locale('vi');
  void set(Locale l) => state = l;
}

final _testLocale = NotifierProvider<_LocaleBox, Locale>(_LocaleBox.new);
