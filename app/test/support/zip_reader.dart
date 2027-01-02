import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/data/export/zip_store.dart';

/// Đọc lại zip do [zipStore] tạo (chỉ để test kiểm tra; ứng dụng chưa có màn nhập gói). Tệp không hợp lệ ném [FormatException].
List<ArchiveFile> unzipStore(Uint8List zip) {
  if (zip.length < 22) throw const FormatException('Tệp zip quá ngắn');
  final bd = ByteData.sublistView(zip);
  final end = zip.length - 22;
  if (bd.getUint32(end, Endian.little) != 0x06054b50) throw const FormatException('Không tìm thấy phần cuối của zip');
  final count = bd.getUint16(end + 10, Endian.little);
  var p = bd.getUint32(end + 16, Endian.little);
  final out = <ArchiveFile>[];
  for (var i = 0; i < count; i++) {
    if (p + 46 > zip.length || bd.getUint32(p, Endian.little) != 0x02014b50) throw const FormatException('Mục zip hỏng');
    final size = bd.getUint32(p + 24, Endian.little);
    final nameLen = bd.getUint16(p + 28, Endian.little);
    final extra = bd.getUint16(p + 30, Endian.little);
    final comment = bd.getUint16(p + 32, Endian.little);
    final local = bd.getUint32(p + 42, Endian.little);
    final name = utf8.decode(zip.sublist(p + 46, p + 46 + nameLen));
    final dataStart = local + 30 + bd.getUint16(local + 26, Endian.little) + bd.getUint16(local + 28, Endian.little);
    final data = Uint8List.fromList(zip.sublist(dataStart, dataStart + size));
    if (crc32(data) != bd.getUint32(p + 16, Endian.little)) throw const FormatException('Sai CRC');
    out.add(ArchiveFile(name, data));
    p += 46 + nameLen + extra + comment;
  }
  return out;
}
