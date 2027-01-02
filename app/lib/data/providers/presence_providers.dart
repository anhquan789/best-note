import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_presence_gateway.dart';
import '../presence/presence.dart';
import '../repositories/presence_gateway.dart';
import 'members_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng", không giả âm thầm.
final presenceGatewayProvider = Provider<PresenceGateway?>((ref) => ref.watch(releaseModeProvider) ? null : FakePresenceGateway());

/// Những người đang xem [noteId] (mình đứng đầu). Rỗng khi chưa có cổng.
final presenceViewersProvider = StreamProvider.autoDispose.family<List<PresenceViewer>, String>((ref, noteId) async* {
  final gw = ref.watch(presenceGatewayProvider);
  if (gw == null) {
    yield const [];
    return;
  }
  final members = await ref.watch(membersProvider.future);
  final me = ref.watch(meIdProvider);
  await for (final entries in gw.watch(noteId)) {
    yield resolveViewers(entries, members, meId: me);
  }
});
