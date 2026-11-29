/// Thư mục ghi chú của không gian (một cấp, không có quyền riêng: quyền theo vai trò).
class Folder {
  const Folder({required this.id, required this.name, required this.count, required this.colorIndex});
  final String id, name;
  final int count, colorIndex;

  Folder copyWith({String? name, int? colorIndex, int? count}) => Folder(id: id, name: name ?? this.name, count: count ?? this.count, colorIndex: colorIndex ?? this.colorIndex);
}
