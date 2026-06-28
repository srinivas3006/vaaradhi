import '../../data/models/auth_response_model.dart';
import '../../data/models/token_request_model.dart';
import '../../data/models/user_model.dart';
import '../../data/models/location_request.dart';

abstract class AuthRepository {
  Future<AuthData> login(LoginPayload payload);
  Future<AuthData> register(RegisterPayload payload);
  Future<void> logout({bool logoutAllDevices = false});
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile(Map<String, dynamic> data);
  Future<void> updateLocation(LocationRequest request);
  Future<void> changePassword(String currentPassword, String newPassword, String newPasswordConfirm);
  Future<void> resetPasswordRequest(String email);
  Future<void> resetPasswordVerify(String email, String token);
  Future<void> resetPasswordConfirm(String email, String token, String newPassword, String newPasswordConfirm);
  Future<List<dynamic>> getSessions();
  Future<void> deleteSession(String sessionId);
  Future<bool> hasToken();
}
