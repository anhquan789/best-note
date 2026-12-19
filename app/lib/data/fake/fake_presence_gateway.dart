import 'dart:async';

import '../presence/presence.dart';
import '../repositories/presence_gateway.dart';

/// Bản giả điều khiển được bằng [set]. Chỉ debug và test.
class FakePresenceGateway implements PresenceGateway {
  final _state = <String, List<PresenceEntry>>{};
  final _controllers = <String, StreamController<List<PresenceEntry>>>{};

  void set(String noteId, List<PresenceEntry> entries) {
    _state[noteId] = entries;
    _controllers[noteId]?.add(entries);
  }

  @override
  Stream<List<PresenceEntry>> watch(String noteId) async* {
    yield _state[noteId] ?? const [];
    final c = _controllers.putIfAbsent(noteId, () => StreamController<List<PresenceEntry>>.broadcast());
    yield* c.stream;
  }
}
