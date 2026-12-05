/// Lớp bố cục theo bề rộng cửa sổ (dp), không theo loại máy.
enum LayoutClass { compact, medium, expanded }

/// Compact < 600dp, Medium 600–839dp, Expanded ≥ 840dp.
LayoutClass layoutClassFor(double widthDp) => widthDp < 600
    ? LayoutClass.compact
    : (widthDp < 840 ? LayoutClass.medium : LayoutClass.expanded);

const navItemChoices = [3, 4];

/// Số mục thanh điều hướng hợp lệ (chỉ 3 hoặc 4); giá trị lạ về 3.
int normalizeNavItems(Object? v) => v == 4 && v is int ? 4 : 3;

/// Mã các mục: 3 mục = ghi chú, lịch, cài đặt; 4 mục thêm Thông báo trước Cài đặt.
List<String> navItemIds(int count) => normalizeNavItems(count) == 4
    ? const ['notes', 'calendar', 'notifications', 'settings']
    : const ['notes', 'calendar', 'settings'];

/// Thanh điều hướng nằm bên (máy bảng) khi cửa sổ không còn compact.
bool navAtSide(LayoutClass c) => c != LayoutClass.compact;
