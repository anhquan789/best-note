import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';

/// Khung khai báo (bước ĐỎ).
final authRepositoryProvider = Provider<AuthRepository>((ref) => throw UnimplementedError('authRepositoryProvider'));

class AuthUiState {
  const AuthUiState({this.busy = false, this.error});
  final bool busy;
  final AuthErrorCode? error;
}

class AuthController extends Notifier<AuthUiState> {
  @override
  AuthUiState build() => throw UnimplementedError('AuthController.build');

  Future<bool> signInWith(AuthProviderKind kind) => throw UnimplementedError('signInWith');
  Future<bool> reauthenticate() => throw UnimplementedError('reauthenticate');
  Future<void> signOut() => throw UnimplementedError('signOut');
}

final authControllerProvider = NotifierProvider<AuthController, AuthUiState>(AuthController.new);
