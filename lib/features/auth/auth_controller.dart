import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/auth_repository.dart';
import 'data/models.dart';
import '../../providers/core_providers.dart';
import '../../core/services/notification_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  const AuthState._({required this.status, this.user});
  const AuthState.unknown() : this._(status: AuthStatus.unknown);
  const AuthState.authenticated(UserModel user) : this._(status: AuthStatus.authenticated, user: user);
  const AuthState.unauthenticated() : this._(status: AuthStatus.unauthenticated);
}

class AuthNotifier extends Notifier<AuthState> {
  late AuthRepository repository;
  final StreamController<void> _controller = StreamController.broadcast();
  Stream<void> get changes => _controller.stream;

  @override
  AuthState build() {
    repository = ref.read(authRepositoryProvider);
    return const AuthState.unknown();
  }

  Future<void> restoreSession() async {
    final user = await repository.me();
    if (user != null) {
      state = AuthState.authenticated(user);
    } else {
      state = const AuthState.unauthenticated();
    }
    _controller.add(null);
  }

  Future<String?> login({required String email, required String password, String? deviceId, String? fcmToken}) async {
    final error = await repository.login(
      email: email,
      password: password,
      deviceId: deviceId,
      fcmToken: fcmToken ?? await NotificationService().currentToken(),
    );
    if (error != null) return error;
    
    final user = await repository.me();
    if (user != null) {
      state = AuthState.authenticated(user);
    }
    _controller.add(null);
    return null;
  }

  Future<String?> register({
    required String email,
    required String password,
    required String passwordConfirm,
    required String name,
    String preferredLanguage = 'en',
    String? deviceId,
    String? fcmToken,
  }) async {
    final error = await repository.register(
      email: email,
      password: password,
      passwordConfirm: passwordConfirm,
      name: name,
      preferredLanguage: preferredLanguage,
      deviceId: deviceId,
      fcmToken: fcmToken ?? await NotificationService().currentToken(),
    );
    if (error != null) return error;
    final user = await repository.me();
    if (user != null) {
      state = AuthState.authenticated(user);
    }
    _controller.add(null);
    return null;
  }

  Future<void> logout() async {
    await repository.logout();
    state = const AuthState.unauthenticated();
    _controller.add(null);
  }

  Future<void> clearLocalSession() async {
    await repository.clearLocalSession();
    state = const AuthState.unauthenticated();
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
