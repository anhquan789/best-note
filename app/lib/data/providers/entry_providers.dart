import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/unavailable_share_repository.dart';
import 'comments_providers.dart';
import 'devices_providers.dart';
import 'gcal_providers.dart';
import 'inbox_providers.dart';
import 'plan_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import 'share_link_providers.dart';
import 'share_providers.dart';
import 'versions_providers.dart';

/// Lối vào chỉ hiện khi tính năng phía sau dùng được (Q262). Suy ra từ CỔNG, không từ cờ cứng: có cổng thật thì lối vào tự hiện lại.
/// Địa chỉ mở thẳng vẫn hoạt động và tự báo "chưa khả dụng".
enum Entry { plan, gcal, devices, versions, inbox, comments, noteShare, eventShare, inviteLink, labs }

final entryAvailableProvider = Provider.family<bool, Entry>((ref, e) => switch (e) {
      Entry.plan => ref.watch(planGatewayProvider) != null,
      Entry.gcal => ref.watch(gcalGatewayProvider) != null,
      Entry.devices => ref.watch(devicesGatewayProvider) != null,
      Entry.versions => ref.watch(versionsRepositoryProvider) != null,
      Entry.inbox => ref.watch(inboxRepositoryProvider) != null,
      Entry.comments => ref.watch(commentsRepositoryProvider) != null,
      Entry.noteShare => ref.watch(shareAvailableProvider) && ref.watch(shareRepositoryProvider) is! UnavailableShareRepository,
      Entry.eventShare => ref.watch(shareLinkGatewayProvider) != null,
      Entry.inviteLink => ref.watch(inviteLinkGatewayProvider) != null,
      // Ba màn thử (gõ, gộp ngoại tuyến, hoàn thành việc) dùng dữ liệu bịa: chỉ dành cho bản phát triển; router cũng chặn đường dẫn.
      Entry.labs => !ref.watch(releaseModeProvider),
    });
