import 'package:flutter/foundation.dart';
import 'models.dart';
import 'auth_remote_datasource.dart';
import 'token_manager.dart';
import '../../../core/utils/device_info_util.dart';
import '../../../core/utils/error_message_ext.dart';

class AuthRepository {
  final TokenManager tokenManager;
  final AuthRemoteDataSource remote;

  AuthRepository({required this.remote, required this.tokenManager});

  Future<UserModel?> me() async {
    var access = await tokenManager.getAccessToken();
    if (access == null) {
      final refreshed = await tokenManager.refreshIfNeeded();
      if (!refreshed) return null;
      access = await tokenManager.getAccessToken();
      if (access == null) return null;
    }

    try {
      final user = await remote.me(accessToken: access);
      return user;
    } catch (e) {
      if (kDebugMode) debugPrint('me() first attempt failed: $e');
      final refreshed = await tokenManager.refreshIfNeeded();
      if (refreshed) {
        final newAccess = await tokenManager.getAccessToken();
        if (newAccess != null) {
          try {
            return await remote.me(accessToken: newAccess);
          } catch (retryErr) {
            if (kDebugMode) debugPrint('me() retry failed: $retryErr');
          }
        }
      }
      return null;
    }
  }

  Future<String?> login({required String email, required String password, String? deviceId, String? fcmToken}) async {
    try {
      final deviceInfo = await DeviceInfoUtil.getDeviceInfo();
      final resolvedDeviceId = await _resolveDeviceId(deviceId ?? deviceInfo.deviceId);
      final tokens = await remote.login(
        email: email,
        password: password,
        deviceId: resolvedDeviceId,
        deviceName: deviceInfo.deviceName,
        deviceType: deviceInfo.deviceType,
        fcmToken: fcmToken,
      );
      await tokenManager.persistTokens(tokens);
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('login() failed: $e');
      return e.errorMessage;
    }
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
    try {
      final deviceInfo = await DeviceInfoUtil.getDeviceInfo();
      final resolvedDeviceId = await _resolveDeviceId(deviceId ?? deviceInfo.deviceId);
      final tokens = await remote.register(
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        name: name,
        preferredLanguage: preferredLanguage,
        deviceId: resolvedDeviceId,
        deviceName: deviceInfo.deviceName,
        deviceType: deviceInfo.deviceType,
        fcmToken: fcmToken,
      );
      await tokenManager.persistTokens(tokens);
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('register() failed: $e');
      return e.errorMessage;
    }
  }

  Future<void> logout() async {
    final refresh = await tokenManager.getRefreshToken();
    if (refresh != null) {
      try {
        await remote.logout(refresh: refresh);
      } catch (_) {}
    }
    await tokenManager.clear();
  }

  Future<void> clearLocalSession() => tokenManager.clear();

  Future<Map<String, dynamic>> requestPasswordReset({required String email}) {
    return remote.requestPasswordReset(email: email);
  }

  Future<Map<String, dynamic>> verifyPasswordReset({required String email, required String token}) {
    return remote.verifyPasswordReset(email: email, token: token);
  }

  Future<Map<String, dynamic>> confirmPasswordReset({
    required String email,
    required String token,
    required String newPassword,
    required String newPasswordConfirm,
  }) {
    return remote.confirmPasswordReset(
      email: email,
      token: token,
      newPassword: newPassword,
      newPasswordConfirm: newPasswordConfirm,
    );
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirm,
  }) async {
    final access = await tokenManager.getAccessToken();
    if (access == null) return 'Not authenticated.';
    try {
      await remote.changePassword(
        accessToken: access,
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirm: newPasswordConfirm,
      );
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('changePassword() failed: $e');
      return e.errorMessage;
    }
  }

  Future<List<DeviceSession>> getSessions() async {
    final access = await tokenManager.getAccessToken();
    if (access == null) return [];
    try {
      return await remote.getSessions(accessToken: access);
    } catch (e) {
      if (kDebugMode) debugPrint('getSessions() failed: $e');
      return [];
    }
  }

  Future<String?> deleteSession(String sessionId) async {
    final access = await tokenManager.getAccessToken();
    if (access == null) return 'Not authenticated.';
    try {
      await remote.deleteSession(sessionId: sessionId, accessToken: access);
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('deleteSession() failed: $e');
      return e.errorMessage;
    }
  }

  Future<String> _resolveDeviceId(String? provided) async {
    if (provided != null && provided.isNotEmpty) return provided;
    final existing = await tokenManager.readDeviceId();
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = 'varadhi-${DateTime.now().millisecondsSinceEpoch}';
    await tokenManager.saveDeviceId(generated);
    return generated;
  }
}
