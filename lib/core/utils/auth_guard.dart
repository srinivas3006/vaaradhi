import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../state/auth_cubit.dart';

class AuthGuard {
  /// Executes the [action] if the user is authenticated.
  /// If the user is a guest, it navigates to the login screen.
  /// Upon successful login, it pops the login screen and automatically executes [action].
  static Future<void> guardAction(BuildContext context, VoidCallback action) async {
    final authState = context.read<AuthCubit>().state;

    if (authState.isLoggedIn) {
      action();
    } else {
      // User is a guest, navigate to Login Screen
      // The Login screen should naturally pop back upon success if it wasn't a replacement.
      // We will push the login screen, wait for it to return, and check auth state again.
      await Navigator.pushNamed(context, '/login');
      
      // After returning from login screen, verify if they successfully logged in.
      if (context.mounted) {
        final newAuthState = context.read<AuthCubit>().state;
        if (newAuthState.isLoggedIn) {
          action();
        }
      }
    }
  }
}
