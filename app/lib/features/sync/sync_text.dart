import '../../core/widgets/app_widgets.dart';
import '../../data/db/outbox_op.dart';
import '../../data/sync/sync_coordinator.dart';

class SyncItem {
  const SyncItem({required this.icon, required this.tone, required this.title, required this.subtitle});
  final String icon, title, subtitle;
  final NoteTone tone;
}

SyncItem describeOp(OutboxOp op) => throw UnimplementedError();

class SyncHeadline {
  const SyncHeadline(this.title, this.text);
  final String title, text;
}

SyncHeadline syncHeadline(SyncStatus s) => throw UnimplementedError();

String formatLastSynced(DateTime? at, DateTime now, String tz) => throw UnimplementedError();
