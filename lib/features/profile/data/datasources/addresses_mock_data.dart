import '../../domain/entities/saved_address_entity.dart';

/// Static mock addresses for UI development (Firestore not wired yet).
class AddressesMockData {
  AddressesMockData._();

  static List<SavedAddressEntity> get initial => [
        const SavedAddressEntity(
          id: 'addr-1',
          label: 'Home',
          houseFlat: 'Flat 402, Sunrise Apartments',
          street: '14 MG Road, Bandra West',
          address: 'Flat 402, Sunrise Apartments, 14 MG Road, Bandra West',
          city: 'Mumbai',
          state: 'Maharashtra',
          pincode: '400050',
          landmark: 'Near Bandra Station',
          isDefault: true,
        ),
        const SavedAddressEntity(
          id: 'addr-2',
          label: 'Office',
          houseFlat: 'WeWork, 3rd Floor',
          street: 'BKC G Block',
          address: 'WeWork, 3rd Floor, BKC G Block',
          city: 'Mumbai',
          state: 'Maharashtra',
          pincode: '400051',
          isDefault: false,
        ),
      ];
}
