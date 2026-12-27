// Chạy tay trên máy thật (một lần: `flutter create --platforms=android,ios .`, rồi `flutter run`):
// "máy kia" chèn một dấu • mỗi giây ở đầu khối trong lúc bạn gõ Telex, VNI hoặc tiếng Nhật.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:r4_spike/ot.dart';

import 'bound_field.dart';

void main() => runApp(const MaterialApp(home: Scaffold(body: SafeArea(child: Demo()))));

class Demo extends StatefulWidget {
  const Demo({super.key});
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  final server = Server();
  late final other = Client(1, server), me = Client(2, server);
  final field = GlobalKey<BoundFieldState>();
  late final Timer timer;
  var remote = false, hold = true;

  @override
  void initState() {
    super.initState();
    other.local([const Op(K.ins, blocksKey, s: 'x'), const Op(K.ins, 'x', s: 'gốc: ')]);
    other.push();
    while (me.pullOne()) {}
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!remote) return;
      while (other.pullOne()) {}
      other.local([const Op(K.ins, 'x', s: '•')]);
      other.push();
      field.currentState?.remoteArrived();
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SwitchListTile(title: const Text('Máy kia gõ mỗi giây'), value: remote, onChanged: (v) => setState(() => remote = v)),
      SwitchListTile(title: const Text('Hoãn khi đang soạn'), value: hold, onChanged: (v) => setState(() => hold = v)),
      BoundField(key: field, client: me, block: 'x', holdWhileComposing: hold),
    ],
  );
}
