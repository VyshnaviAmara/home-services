import '../entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<UserProfileEntity?> getProfile(String userId);
  Future<void> saveProfile({required String userId, required UserProfileEntity profile});
  Future<bool> isProfileComplete(String userId);
}
