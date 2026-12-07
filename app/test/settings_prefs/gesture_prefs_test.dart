import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-GESTURES: cử chỉ và phản hồi, chỉ lưu trên máy này.
void main() {
  test('mặc định khớp prototype', () {
    final g = readGesturePrefs(const ScopedValues());
    expect((g.swipeLeft, g.swipeRight, g.longPress, g.fab, g.haptics, g.sounds), (SwipeAction.trash, SwipeAction.pin, LongPressAction.select, FabAction.note, true, false));
  });

  test('tất cả thuộc phạm vi máy này và có trong danh sách cài đặt', () {
    for (final d in [defGestSwipeL, defGestSwipeR, defGestLong, defGestFab, defHaptics, defSounds]) {
      expect(d.scope, SettingScope.device, reason: d.id);
      expect(settingDefs, contains(d));
    }
  });

  test('đặt rồi đọc lại', () {
    final v = const ScopedValues().set(defGestFab, 'quick').set(defGestLong, 'menu').set(defHaptics, false).set(defSounds, true);
    final g = readGesturePrefs(v);
    expect((g.fab, g.longPress, g.haptics, g.sounds), (FabAction.quick, LongPressAction.menu, false, true));
  });

  test('giá trị lạ về mặc định, không sập', () {
    final g = readGesturePrefs(const ScopedValues({'device:gest_swipe_l': 'bay', 'device:gest_fab': 'x'}));
    expect((g.swipeLeft, g.fab), (SwipeAction.trash, FabAction.note));
  });

  group('trùng cử chỉ hai bên', () {
    test('chỉ trùng khi cùng hành động khác "Giữ nguyên"', () {
      expect(swipeConflict(SwipeAction.pin, SwipeAction.pin), isTrue);
      expect(swipeConflict(SwipeAction.none, SwipeAction.none), isFalse);
      expect(swipeConflict(SwipeAction.trash, SwipeAction.pin), isFalse);
    });
    test('đặt bên trái giống bên phải thì hoán đổi, không bao giờ trùng', () {
      final v = setSwipe(const ScopedValues(), left: SwipeAction.pin);
      final g = readGesturePrefs(v);
      expect((g.swipeLeft, g.swipeRight), (SwipeAction.pin, SwipeAction.trash));
    });
    test('đặt bên phải giống bên trái thì hoán đổi', () {
      final g = readGesturePrefs(setSwipe(const ScopedValues(), right: SwipeAction.trash));
      expect((g.swipeLeft, g.swipeRight), (SwipeAction.pin, SwipeAction.trash));
    });
    test('dữ liệu lưu bị trùng thì khi đọc bên phải về "Giữ nguyên"', () {
      final g = readGesturePrefs(const ScopedValues({'device:gest_swipe_l': 'move', 'device:gest_swipe_r': 'move'}));
      expect((g.swipeLeft, g.swipeRight), (SwipeAction.move, SwipeAction.none));
    });
  });

  group('quyền theo vai trò', () {
    test('Người xem/bình luận: Xóa và Chuyển thư mục bị khóa, Ghim vẫn dùng', () {
      for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        expect(swipeAllowed(SwipeAction.trash, r), isFalse, reason: '$r');
        expect(swipeAllowed(SwipeAction.move, r), isFalse);
        expect(swipeAllowed(SwipeAction.pin, r), isTrue);
        expect(swipeAllowed(SwipeAction.none, r), isTrue);
      }
    });
    test('Người chỉnh sửa trở lên dùng được hết', () {
      for (final r in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
        for (final a in SwipeAction.values) {
          expect(swipeAllowed(a, r), isTrue);
        }
      }
    });
    test('cử chỉ bị khóa hiệu lực thành "Giữ nguyên" nhưng không đổi cài đặt đã lưu', () {
      expect(effectiveSwipe(SwipeAction.trash, WorkspaceRole.viewer), SwipeAction.none);
      expect(effectiveSwipe(SwipeAction.pin, WorkspaceRole.viewer), SwipeAction.pin);
    });
  });

  test('đặt lại cử chỉ về mặc định xóa cả sáu cài đặt', () {
    final dirty = const ScopedValues().set(defGestFab, 'quick').set(defHaptics, false).set(defGestSwipeL, 'move');
    expect(readGesturePrefs(resetGesturePrefs(dirty)), readGesturePrefs(const ScopedValues()));
  });
}
