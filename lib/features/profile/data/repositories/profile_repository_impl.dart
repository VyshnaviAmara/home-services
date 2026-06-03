import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDatasource _remote;

  @override
  Future<UserProfileEntity?> getProfile(String userId) {
    return _remote.getProfile(userId);
  }

  @override
  Future<void> saveProfile({
    required String userId,
    required UserProfileEntity profile,
  }) {
    return _remote.saveProfile(
      userId: userId,
      profile: UserProfileModel.fromEntity(profile),
    );
  }

  @override
  Future<bool> isProfileComplete(String userId) async {
    final profile = await getProfile(userId);
    return profile?.isComplete ?? false;
  }
}
