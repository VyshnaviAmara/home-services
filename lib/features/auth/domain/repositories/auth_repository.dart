import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<void> sendOtp({required String phoneNumber});
  Future<UserEntity> verifyOtp({required String verificationId, required String otp});
  Future<void> signOut();
  Future<UserEntity?> getCurrentUser();
  String? get currentUserId;
}
