import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q328: khối do bản app mới hơn ghi hiện ra, chỉ đọc, và không thao tác nào của trình soạn đổi được nó.
const args = EditorArgs(noteId: 'n1');
const _foreign = DocBlock(id: 'la', kind: DocBlockKind.paragraph, text: 'Sơ đồ', foreign: {'id': 'la', 'kind': 'drawing', 'text': 'Sơ đồ'});

class _Repo extends FakeNoteDocumentsRepository {
  _Repo() : super(FakeDocumentsScenario.normal);

  @override
  Future<NoteDocument> load(String id) async => const NoteDocument(id: 'n1', title: 'Ghi chú', blocks: [_foreign]);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('khối lạ: chỉ đọc, có dòng giải thích, các thao tác sửa bỏ qua nó', (tester) async {
    final c = ProviderContainer(overrides: [
      eventNoteSourceProvider.overrideWith((ref, id) => null),
      eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
      noteDocumentsRepositoryProvider.overrideWithValue(_Repo()),
      currentRoleProvider.overrideWith(_Owner.new),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: EditorPage(args: args)))));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final field = tester.widget<TextField>(find.descendant(of: find.byKey(const Key('block-la')), matching: find.byType(TextField)));
    expect(field.readOnly, isTrue);
    expect(find.text(lookupAppLocalizations(const Locale('vi')).edBlockNewer), findsOneWidget);

    final ed = c.read(editorProvider(args).notifier);
    ed.setText('la', 'đè');
    ed.setKind('la', DocBlockKind.heading);
    ed.setHighlight('la', 2);
    expect(c.read(editorProvider(args)).value!.doc.blocks.single, same(_foreign));
    final linked = ed.appendLink('Khác')!;
    final blocks = c.read(editorProvider(args)).value!.doc.blocks;
    expect(blocks.first, same(_foreign));
    expect(blocks.last.id, linked);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
