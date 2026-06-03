import '../../domain/entities/saved_address_entity.dart';
import '../../domain/entities/user_profile_entity.dart';

class ProfileMappers {
  ProfileMappers._();

  static const String primaryAddressId = 'primary';

  static SavedAddressEntity? toPrimaryAddress(UserProfileEntity? profile) {
    if (profile == null || !profile.isComplete) return null;
    return SavedAddressEntity(
      id: primaryAddressId,
      label: 'Home',
      address: profile.address,
      city: profile.city,
      pincode: profile.pincode,
      landmark: profile.landmark,
      isDefault: true,
    );
  }
}
