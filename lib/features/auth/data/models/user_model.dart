import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.phoneNumber,
    super.profileComplete,
  });

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    final profile = data['profile'] as Map<String, dynamic>?;
    final isComplete = profile?['isComplete'] as bool? ?? false;

    return UserModel(
      id: id,
      phoneNumber: data['phoneNumber'] as String? ?? '',
      profileComplete: isComplete,
    );
  }

  Map<String, dynamic> toCreateMap(String phoneNumber) {
    return {
      'phoneNumber': phoneNumber,
      'profile': null,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}
