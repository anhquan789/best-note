import '../firebase/doc_store.dart';
import '../repositories/auth_repository.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalCloudId;
import 'functions_gateway.dart';

/// Đưa tên hiển thị mới lên tài khoản đăng nhập (kèm làm mới token) rồi vào các không gian chung bằng `syncMemberProfile` (Q190).
/// Tên không gửi từ máy khách: Function lấy từ token. Không có không gian chung thì không gọi hàm (đổi tên không phụ thuộc Functions đã deploy).
/// Lỗi (tài khoản, mạng, hàm) được ném ra để người dùng biết tên chưa lên tới không gian chung.
Future<void> publishProfileName({required ProfileNamePublisher auth, required DocStore store, required FunctionsGateway functions, required String uid, required String name}) async {
  await auth.publishDisplayName(name);
  final List<DocSnap> memberships;
  try {
    memberships = await store.list('users/$uid/memberships', limit: 500);
  } on DocPermissionDenied {
    return; // Rules R3 chưa deploy: chưa thể có không gian chung.
  }
  if (memberships.every((m) => isPersonalCloudId(m.id))) return;
  await functions.call('syncMemberProfile', const {});
}
