import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/models/token_request_model.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

// Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(dio, secureStorage);
});

// Auth State Provider
enum AuthStatus { initial, authenticated, unauthenticated, guest }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final repository = ref.read(authRepositoryProvider);
    try {
      if (!await repository.hasToken()) {
        state = state.copyWith(status: AuthStatus.unauthenticated, isLoading: false);
        return;
      }
      final user = await repository.getProfile();
      state = state.copyWith(status: AuthStatus.authenticated, user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.unauthenticated, isLoading: false);
    }
  }

  Future<bool> login(LoginPayload payload) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final repository = ref.read(authRepositoryProvider);
    try {
      final authData = await repository.login(payload);
      state = state.copyWith(status: AuthStatus.authenticated, user: authData.user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please check your credentials.',
      );
      return false;
    }
  }

  Future<bool> register(RegisterPayload payload) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final repository = ref.read(authRepositoryProvider);
    try {
      final authData = await repository.register(payload);
      state = state.copyWith(status: AuthStatus.authenticated, user: authData.user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please try again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    final repository = ref.read(authRepositoryProvider);
    try {
      await repository.logout();
    } finally {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  void loginAsGuest() {
    state = const AuthState(status: AuthStatus.guest);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
