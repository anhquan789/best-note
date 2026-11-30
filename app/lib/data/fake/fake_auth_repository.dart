import 'dart:async';

import '../repositories/auth_repository.dart';

/// Khung khai báo (bước ĐỎ).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initial, Completer<void>? gate});

  int get signInCalls => throw UnimplementedError('signInCalls');
  void failNext(AuthErrorCode code) => throw UnimplementedError('failNext');
  void throwNext(Object error) => throw UnimplementedError('throwNext');
  void expireSession() => throw UnimplementedError('expireSession');

  @override
  AuthUser? get currentUser => throw UnimplementedError('currentUser');
  @override
  Stream<AuthUser?> get authStateChanges => throw UnimplementedError('authStateChanges');
  @override
  Future<AuthUser> signIn(AuthProviderKind kind) => throw UnimplementedError('signIn');
  @override
  Future<AuthUser> reauthenticate() => throw UnimplementedError('reauthenticate');
  @override
  Future<void> signOut() => throw UnimplementedError('signOut');
}
