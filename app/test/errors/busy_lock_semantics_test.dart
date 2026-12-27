import 'package:best_note/core/widgets/busy_lock.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q322: vùng "đang lưu" là vùng đọc tự động, nên chỉ được đọc đúng câu đó, không đọc lại cả biểu mẫu.
void main() {
  testWidgets('đang lưu: trình đọc chỉ nghe "đang lưu", nội dung biểu mẫu vẫn là các mục riêng', (tester) async {
    final handle = tester.ensureSemantics();
    final vi = lookupAppLocalizations(const Locale('vi'));
    Widget app({required bool busy}) => MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: BusyLock(busy: busy, child: const Column(children: [Text('Tiêu đề'), Text('Ghi chú dài')]))),
        );
    await tester.pumpWidget(app(busy: true));
    expect(find.semantics.byLabel(vi.daySaving), findsOne);
    expect(find.semantics.byLabel('Tiêu đề'), findsOne);
    expect(find.semantics.byLabel('Ghi chú dài'), findsOne);
    await tester.pumpWidget(app(busy: false));
    expect(find.semantics.byLabel(vi.daySaving), findsNothing);
    handle.dispose();
  });
}
