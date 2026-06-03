import '../../domain/entities/user_profile_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.fullName,
    required super.address,
    required super.city,
    required super.pincode,
    super.landmark,
    super.isComplete,
  });

  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    return UserProfileModel(
      fullName: map['fullName'] as String? ?? '',
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      pincode: map['pincode'] as String? ?? '',
      landmark: map['landmark'] as String?,
      isComplete: map['isComplete'] as bool? ?? false,
    );
  }

  factory UserProfileModel.fromEntity(UserProfileEntity entity) {
    return UserProfileModel(
      fullName: entity.fullName,
      address: entity.address,
      city: entity.city,
      pincode: entity.pincode,
      landmark: entity.landmark,
      isComplete: entity.isComplete,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'address': address,
      'city': city,
      'pincode': pincode,
      'landmark': landmark,
      'isComplete': isComplete,
    };
  }
}
