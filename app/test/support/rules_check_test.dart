import 'dart:io';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rules_check.dart';

void main() {
  final rules = File('../firebase/firestore.rules').readAsStringSync();
  const path = 'workspaces/p_u1/tags/a';
  final tag = <String, Object?>{'name': 'g', 'icon': 'x', 'updatedAt': serverTimestamp, 'updatedBy': 'u1'};

  String? verdict(String source) => RulesCheck.parse(source).check(DocWrite.set(path, tag, merge: false), null, tag, (_) => null);

  test('danh sách trường đọc từ tệp Rules: thêm trường vào Rules thì kho giả cho theo', () {
    expect(verdict(rules), contains('icon'));
    final widened = rules.replaceFirst("['name', 'colorIndex', 'mergedInto',", "['name', 'icon', 'colorIndex', 'mergedInto',");
    expect(widened, isNot(rules));
    expect(verdict(widened), isNull);
  });

  test('Rules đổi cách viết làm không đọc được: ném, không lặng lẽ bỏ kiểm', () {
    expect(() => RulesCheck.parse(rules.replaceAll('function tagShape', 'function shapeOfTag')), throwsStateError);
  });

  test('cả lô được hay cả lô bị từ chối; seed bỏ qua kiểm', () async {
    final store = InMemoryDocStore();
    final saved = InMemoryDocStore.defaultCheck;
    addTearDown(() => InMemoryDocStore.defaultCheck = saved);
    InMemoryDocStore.defaultCheck = RulesCheck.parse(rules).check;
    final good = DocWrite.set('workspaces/p_u1/tags/ok', {'name': 'g', 'updatedAt': serverTimestamp, 'updatedBy': 'u1'});
    await expectLater(store.commit([good, DocWrite.set(path, tag)]), throwsA(isA<DocPermissionDenied>()));
    expect(await store.get('workspaces/p_u1/tags/ok'), isNull);
    await store.seed([DocWrite.set(path, tag)]);
    expect((await store.get(path))!['icon'], 'x');
  });
}
