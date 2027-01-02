import '../data/sync/connectivity_states.dart';
import 'app_localizations.dart';

/// Chuỗi của luồng thông báo, trạng thái kết nối và nhóm hủy diệt của không gian cần chọn theo giá trị. Văn bản nằm trong ARB.
extension FlowsL10n on AppLocalizations {
  List<String> get wsDangerDeleteEffects => [wsDangerDeleteEffect1, wsDangerDeleteEffect2, wsDangerDeleteEffect3];

  /// Ba hệ quả khi rời không gian: (tiêu đề, mô tả).
  List<(String, String)> get wsDangerLeaveEffects => [
        (wsDangerLeaveEffect1Title, wsDangerLeaveEffect1Text),
        (wsDangerLeaveEffect2Title, wsDangerLeaveEffect2Text),
        (wsDangerLeaveEffect3Title, wsDangerLeaveEffect3Text),
      ];

  /// Tên thao tác ở danh sách "Cần mạng hay không?".
  String offlineActionLabel(OfflineAction a) => switch (a.id) {
        'ws-create' => offlineActWsCreateLabel,
        'ws-delete' => offlineActWsDeleteLabel,
        'invite' => offlineActInviteLabel,
        'invite-link' => offlineActInviteLinkLabel,
        'search-remote' => offlineActSearchRemoteLabel,
        'gcal' => offlineActGcalLabel,
        'delete-account' => offlineActDeleteAccountLabel,
        'read' => offlineActReadLabel,
        'edit' => offlineActEditLabel,
        'event' => offlineActEventLabel,
        'comment' => offlineActCommentLabel,
        _ => offlineActTrashRestoreLabel,
      };

  /// Động từ ghép vào "Cần mạng để …".
  String offlineActionVerb(OfflineAction a) => switch (a.id) {
        'ws-create' => offlineActWsCreateVerb,
        'ws-delete' => offlineActWsDeleteVerb,
        'invite' => offlineActInviteVerb,
        'invite-link' => offlineActInviteLinkVerb,
        'search-remote' => offlineActSearchRemoteVerb,
        'gcal' => offlineActGcalVerb,
        'delete-account' => offlineActDeleteAccountVerb,
        'read' => offlineActReadVerb,
        'edit' => offlineActEditVerb,
        'event' => offlineActEventVerb,
        'comment' => offlineActCommentVerb,
        _ => offlineActTrashRestoreVerb,
      };
}
