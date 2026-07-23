import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/auth_controller.dart';

class AuthGuard {
  /// Executes the [action] if the user is authenticated.
  /// If the user is a guest, it navigates to the login screen.
  /// Upon successful login, it pops the login screen and automatically executes [action].
  static Future<void> guardAction(BuildContext context, VoidCallback action) async {
    final container = ProviderScope.containerOf(context);
    final authState = container.read(authNotifierProvider);

    if (authState.status == AuthStatus.authenticated) {
      action();
    } else {
      await Navigator.pushNamed(context, '/login');
      
      if (context.mounted) {
        final newAuthState = container.read(authNotifierProvider);
        if (newAuthState.status == AuthStatus.authenticated) {
          action();
        }
      }
    }
  }
}
