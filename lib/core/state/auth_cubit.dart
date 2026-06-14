import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:varadhi/core/models/user_model.dart';

class AuthState {
  final UserModel? user;

  const AuthState({this.user});

  bool get isLoggedIn => user != null;
}

class AuthCubit extends Cubit<AuthState> {
  static const String _userKey = 'user_data';

  AuthCubit() : super(const AuthState()) {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final userJsonStr = prefs.getString(_userKey);
    if (userJsonStr != null) {
      try {
        final Map<String, dynamic> userJson = jsonDecode(userJsonStr);
        final user = UserModel.fromJson(userJson);
        emit(AuthState(user: user));
      } catch (e) {
        // If decoding fails, emit default unauthenticated state
        emit(const AuthState());
      }
    } else {
      emit(const AuthState());
    }
  }

  Future<void> markUserAsRegistered({required String name, required String phone}) async {
    final user = UserModel(
      name: name,
      phone: phone,
      isReporter: true,
      rewardPoints: 0,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    emit(AuthState(user: user));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    emit(const AuthState());
  }
}
