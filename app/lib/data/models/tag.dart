/// Thẻ của không gian. Ghi chú tham chiếu thẻ bằng [id] nên đổi tên không làm mất liên kết.
class Tag {
  const Tag({required this.id, required this.name, required this.colorIndex, required this.count});
  final String id;

  /// Tên đã chuẩn hóa (không '#', không khoảng trắng, chữ thường), xem `normalizeTagName`.
  final String name;
  final int colorIndex, count;

  Tag copyWith({String? name, int? colorIndex, int? count}) => Tag(id: id, name: name ?? this.name, colorIndex: colorIndex ?? this.colorIndex, count: count ?? this.count);
}
