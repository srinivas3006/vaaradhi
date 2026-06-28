import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/data/models/token_request_model.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isGuest;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isGuest = false,
  });

  bool get isLoggedIn => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isGuest,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isGuest: isGuest ?? this.isGuest,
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
      if (!await authRepository.hasToken()) {
        emit(state.copyWith(isLoading: false, clearUser: true));
        return;
      }
      final user = await authRepository.getProfile();
      emit(state.copyWith(user: user, isLoading: false, isGuest: false));
    } catch (e) {
      // Assuming 401 or network error means not logged in
      emit(state.copyWith(isLoading: false, clearUser: true));
    }
  }

  void setGuestMode() {
    emit(state.copyWith(isGuest: true, clearUser: true, clearError: true));
  }

  Future<void> login(LoginPayload payload) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final authData = await authRepository.login(payload);
      emit(state.copyWith(user: authData.user, isLoading: false, isGuest: false));
    } catch (e) {
      String errorMessage = "Login failed. Please check your credentials.";
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map && data.containsKey('message')) {
          errorMessage = data['message'];
        } else if (data is Map && data.containsKey('detail')) {
          errorMessage = data['detail'];
        }
      }
      emit(state.copyWith(error: errorMessage, isLoading: false));
    }
  }

  Future<void> register(RegisterPayload payload) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final authData = await authRepository.register(payload);
      emit(state.copyWith(user: authData.user, isLoading: false, isGuest: false));
    } catch (e) {
      String errorMessage = "Registration failed. Please try again.";
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map && data.containsKey('message')) {
          errorMessage = data['message'];
        } else if (data is Map && data.containsKey('detail')) {
          errorMessage = data['detail'];
        }
      }
      emit(state.copyWith(error: errorMessage, isLoading: false));
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final updatedUser = await authRepository.updateProfile(data);
      emit(state.copyWith(user: updatedUser, isLoading: false, isGuest: false));
    } catch (e) {
      String errorMessage = "Failed to update profile. Please try again.";
      if (e is DioException && e.response?.data != null) {
        final respData = e.response!.data;
        if (respData is Map && respData.containsKey('message')) {
          errorMessage = respData['message'];
        } else if (respData is Map && respData.containsKey('detail')) {
          errorMessage = respData['detail'];
        } else if (respData is Map && respData.containsKey('errors')) {
          final errs = respData['errors'];
          if (errs is Map && errs.containsKey('message')) {
            errorMessage = errs['message'];
          }
        }
      }
      emit(state.copyWith(error: errorMessage, isLoading: false));
      // Note: we can optionally throw it if the UI needs to handle it directly
      rethrow;
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(isLoading: true));
    try {
      await authRepository.logout();
    } finally {
      // Even if API call fails, clear local state
      emit(state.copyWith(clearUser: true, isLoading: false, isGuest: false));
    }
  }
}
