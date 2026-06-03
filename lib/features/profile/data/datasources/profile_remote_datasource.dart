import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/user_profile_model.dart';

class ProfileRemoteDatasource {
  ProfileRemoteDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<UserProfileModel?> getProfile(String userId) async {
    final doc = await _firestore.collection(AppConstants.usersCollection).doc(userId).get();
    if (!doc.exists) return null;

    final data = doc.data();
    final profile = data?['profile'] as Map<String, dynamic>?;
    if (profile == null) return null;

    return UserProfileModel.fromMap(profile);
  }

  Future<void> saveProfile({
    required String userId,
    required UserProfileModel profile,
  }) async {
    await _firestore.collection(AppConstants.usersCollection).doc(userId).set(
      {
        'profile': profile.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
