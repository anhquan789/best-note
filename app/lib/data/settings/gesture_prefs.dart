import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart' show WorkspaceRolePermissions;
import 'setting_scopes.dart';

/// SCR-SET-GESTURES: cử chỉ và phản hồi, chỉ lưu trên máy này.
enum SwipeAction { trash, pin, move, none }

enum LongPressAction { select, menu, preview }

enum FabAction { note, checklist, event, quick }

const defGestSwipeL = SettingDef('gest_swipe_l', SettingScope.device, 'trash');
const defGestSwipeR = SettingDef('gest_swipe_r', SettingScope.device, 'pin');
const defGestLong = SettingDef('gest_long', SettingScope.device, 'select');
const defGestFab = SettingDef('gest_fab', SettingScope.device, 'note');
const defHaptics = SettingDef('fb_haptics', SettingScope.device, true);
const defSounds = SettingDef('fb_sounds', SettingScope.device, false);

const gestureDefs = [defGestSwipeL, defGestSwipeR, defGestLong, defGestFab, defHaptics, defSounds];

T _byName<T extends Enum>(List<T> all, Object? v, T fallback) => all.where((e) => e.name == v).firstOrNull ?? fallback;

class GesturePrefs {
  const GesturePrefs({required this.swipeLeft, required this.swipeRight, required this.longPress, required this.fab, required this.haptics, required this.sounds});
  final SwipeAction swipeLeft, swipeRight;
  final LongPressAction longPress;
  final FabAction fab;
  final bool haptics, sounds;

  @override
  bool operator ==(Object other) => other is GesturePrefs && other.swipeLeft == swipeLeft && other.swipeRight == swipeRight && other.longPress == longPress && other.fab == fab && other.haptics == haptics && other.sounds == sounds;
  @override
  int get hashCode => Object.hash(swipeLeft, swipeRight, longPress, fab, haptics, sounds);
}

/// Hai bên vuốt không được cùng một hành động (trừ "Giữ nguyên").
bool swipeConflict(SwipeAction a, SwipeAction b) => a == b && a != SwipeAction.none;

/// Đọc cài đặt; giá trị lạ về mặc định. Dữ liệu lưu bị trùng hai bên thì bên phải về "Giữ nguyên".
GesturePrefs readGesturePrefs(ScopedValues v) {
  final l = _byName(SwipeAction.values, v.valueOf(defGestSwipeL), SwipeAction.trash);
  var r = _byName(SwipeAction.values, v.valueOf(defGestSwipeR), SwipeAction.pin);
  if (swipeConflict(l, r)) r = SwipeAction.none;
  return GesturePrefs(
    swipeLeft: l,
    swipeRight: r,
    longPress: _byName(LongPressAction.values, v.valueOf(defGestLong), LongPressAction.select),
    fab: _byName(FabAction.values, v.valueOf(defGestFab), FabAction.note),
    haptics: v.valueOf(defHaptics) as bool,
    sounds: v.valueOf(defSounds) as bool,
  );
}

/// Đặt cử chỉ vuốt. Nếu trùng với bên kia thì bên kia nhận hành động cũ của bên này (hoán đổi), nên không bao giờ trùng.
ScopedValues setSwipe(ScopedValues v, {SwipeAction? left, SwipeAction? right}) {
  final cur = readGesturePrefs(v);
  var l = left ?? cur.swipeLeft, r = right ?? cur.swipeRight;
  if (swipeConflict(l, r)) {
    if (left != null) {
      r = cur.swipeLeft;
    } else {
      l = cur.swipeRight;
    }
  }
  return v.set(defGestSwipeL, l.name).set(defGestSwipeR, r.name);
}

/// Xóa và Chuyển thư mục sửa ghi chú chung nên cần quyền chỉnh sửa; Ghim chỉ lưu riêng cho mình.
bool swipeAllowed(SwipeAction a, WorkspaceRole role) => switch (a) {
  SwipeAction.trash || SwipeAction.move => role.canEdit,
  SwipeAction.pin || SwipeAction.none => true,
};

/// Hành động thật khi vuốt: bị khóa thì "Giữ nguyên". Không đổi cài đặt đã lưu.
SwipeAction effectiveSwipe(SwipeAction a, WorkspaceRole role) => swipeAllowed(a, role) ? a : SwipeAction.none;

ScopedValues resetGesturePrefs(ScopedValues v) => gestureDefs.fold(v, (acc, d) => acc.reset(d));
