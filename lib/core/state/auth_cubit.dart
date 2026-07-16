import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/models/user.dart';
import 'package:varadhi/core/repositories/auth_repository.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isLoggedIn => user != null;

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit({required this.authRepository}) : super(const AuthState()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await authRepository.getMe();
      if (response.data != null) {
        emit(state.copyWith(user: response.data, isLoading: false));
      } else {
        emit(state.copyWith(isLoading: false, clearUser: true));
      }
    } catch (e) {
      // Assuming 401 or network error means not logged in
      emit(state.copyWith(isLoading: false, clearUser: true));
    }
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await authRepository.login(email, password);
      if (response.data != null) {
        emit(state.copyWith(user: response.data, isLoading: false));
      } else {
        emit(state.copyWith(error: 'Login failed: No user data returned', isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isLoading: false));
    }
  }

  Future<void> register(String email, String password, String fullName, String phone) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await authRepository.register(email, password, fullName, phone);
      if (response.data != null) {
        emit(state.copyWith(user: response.data, isLoading: false));
      } else {
        emit(state.copyWith(error: 'Registration failed: No user data returned', isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isLoading: false));
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(isLoading: true));
    try {
      await authRepository.logout();
      emit(state.copyWith(clearUser: true, isLoading: false));
    } catch (e) {
      // Even if API call fails, clear local state
      emit(state.copyWith(clearUser: true, isLoading: false));
    }
  }
}
