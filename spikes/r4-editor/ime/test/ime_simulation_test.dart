// MÔ PHỎNG: dùng kênh nhập văn bản giả của flutter_test. KHÔNG thay cho đo trên máy thật (bàn phím thật tự quản vùng soạn).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:r4_spike/ot.dart';
import 'package:r4_spike_ime/bound_field.dart';

/// Mỗi bước là (chữ sau phím, độ dài phần đang soạn ở cuối).
const sequences = {
  'Telex "tiếng"': [('t', 1), ('ti', 2), ('tie', 3), ('tiê', 3), ('tiên', 4), ('tiêng', 5), ('tiếng', 5), ('tiếng ', 0)],
  'VNI "đường"': [('d', 1), ('đ', 1), ('đu', 2), ('đư', 2), ('đưo', 3), ('đươ', 3), ('đươn', 4), ('đương', 5), ('đường', 5), ('đường ', 0)],
  'Nhật "漢字"': [('k', 1), ('か', 1), ('かn', 2), ('かん', 2), ('かんj', 3), ('かんじ', 3), ('漢字', 2), ('漢字', 0)],
};

Future<void> run(WidgetTester tester, List<(String, int)> keys, {required bool hold, required String expectedOutcome}) async {
  final server = Server();
  final other = Client(1, server), me = Client(2, server);
  other.local([const Op(K.ins, blocksKey, s: 'x'), const Op(K.ins, 'x', s: 'gốc: ')]);
  other.push();
  while (me.pullOne()) {}
  final key = GlobalKey<BoundFieldState>();
  await tester.pumpWidget(MaterialApp(home: Material(child: BoundField(key: key, client: me, block: 'x', holdWhileComposing: hold))));
  await tester.showKeyboard(find.byType(TextField));
  const prefix = 'gốc: ';
  var remote = 0;
  var last = TextEditingValue(text: prefix, selection: const TextSelection.collapsed(offset: prefix.length));
  for (final (typed, composing) in keys) {
    // Bàn phím gửi giá trị dựa trên chữ NÓ đang giữ: nếu app vừa đổi chữ thì lấy chữ mới làm nền.
    final shown = key.currentState!.controller.text;
    final base = shown == last.text ? prefix : shown.substring(0, shown.length - _composed(last));
    final text = '${remote == 0 ? prefix : base}$typed';
    last = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
      composing: composing == 0 ? TextRange.empty : TextRange(start: text.length - composing, end: text.length),
    );
    tester.testTextInput.updateEditingValue(last);
    await tester.pump();
    // Sau MỖI phím, máy kia chèn một dấu ở đầu khối.
    while (other.pullOne()) {}
    other.local([const Op(K.ins, 'x', s: '•')]);
    other.push();
    remote++;
    key.currentState!.remoteArrived();
    await tester.pump();
  }
  key.currentState!.remoteArrived();
  me.push();
  while (other.pullOne()) {}
  final mine = key.currentState!.controller.text;
  expect(other.doc.canon().toString(), me.doc.canon().toString(), reason: 'hai máy phải hội tụ');
  final want = '${'•' * remote}$prefix${keys.last.$1}';
  debugPrint('hoãn=$hold "${keys.last.$1}" => "$mine" (${mine == want ? 'đúng' : 'SAI, mong "$want"'})');
  expect(mine == want ? 'đúng' : 'sai', expectedOutcome);
}

int _composed(TextEditingValue v) => v.composing.isValid ? v.composing.end - v.composing.start : 0;

void main() {
  for (final e in sequences.entries) {
    testWidgets('${e.key}: hoãn chữ từ xa khi đang soạn thì không mất, không lặp', (tester) async {
      await run(tester, e.value, hold: true, expectedOutcome: 'đúng');
    });
  }
}
