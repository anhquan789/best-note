import '../firebase/doc_store.dart';
import '../repositories/auth_repository.dart';
import 'functions_gateway.dart';

/// Đưa tên hiển thị mới lên tài khoản đăng nhập rồi vào các không gian chung (Q190).
Future<void> publishProfileName({required ProfileNamePublisher auth, required DocStore store, required FunctionsGateway functions, required String uid, required String name}) =>
    throw UnimplementedError();
