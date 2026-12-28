import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/workspace_peers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/comments/comment_thread_page.dart';
import 'package:best_note/features/comments/comments_list_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => const NoteDocument(id: 'n1', title: 'T', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x')]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Q385: chưa biết người viết là ai (không mạng, chưa có danh sách nhớ): không đoán "Thành viên cũ" ở bất kỳ chỗ nào của màn, và không để lại
/// câu cụt ("Đã xử lý bởi ") hay dấu phẩy lạc cho trình đọc màn hình.
void main() {
  setUpAll(loadTestFonts);
  final at = DateTime.utc(2026, 12, 5);
  final thread = CommentThread(id: 't', noteId: 'n1', blockId: 'b', quote: 'x', createdAt: at, resolved: true, resolvedBy: 'z', resolvedAt: at, comments: [Comment(id: 'c', authorId: 'z', body: 'Chốt nhé', createdAt: at)]);

  for (final lang in ['vi', 'en', 'ja']) {
    for (final (name, page) in <(String, Widget)>[('danh sách', const CommentsListPage(noteId: 'n1')), ('luồng', const CommentThreadPage(noteId: 'n1', threadId: 't'))]) {
      testWidgets('$lang, màn $name', (tester) async {
        final l = lookupAppLocalizations(Locale(lang));
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(ProviderScope(
          overrides: [
            commentsRepositoryProvider.overrideWithValue(FakeCommentsRepository(seed: [thread])),
            noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
            currentRoleProvider.overrideWith(_Owner.new),
            authorDirectoryProvider.overrideWithValue(const AuthorDirectory({}, sure: false)),
          ],
          child: MaterialApp(theme: buildTheme(Brightness.light), locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: page),
        ));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        if (find.text('Chốt nhé').evaluate().isEmpty) {
          await tester.tap(find.byKey(const Key('cmt-filter-resolved'))); // luồng đã xử lý nằm ở bộ lọc riêng
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.text('Chốt nhé'), findsOneWidget);
        expect(find.textContaining(l.commentsUnknownAuthor), findsNothing);
        expect(find.text(l.commentsResolvedBy('')), findsNothing, reason: 'câu cụt');
        expect(find.bySemanticsLabel(RegExp(r'^\s*,')), findsNothing, reason: 'dấu phẩy lạc');
        semantics.dispose();
      });
    }
  }
}
