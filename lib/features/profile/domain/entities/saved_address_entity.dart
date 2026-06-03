import 'package:equatable/equatable.dart';

/// Saved service address for bookings and profile.
class SavedAddressEntity extends Equatable {
  const SavedAddressEntity({
    required this.id,
    required this.label,
    required this.address,
    required this.city,
    required this.pincode,
    this.houseFlat = '',
    this.street = '',
    this.state = '',
    this.landmark,
    this.isDefault = false,
  });

  final String id;
  /// Address type label: Home, Office, Other.
  final String label;
  /// Legacy combined line; prefer [houseFlat] + [street] when set.
  final String address;
  final String city;
  final String pincode;
  final String houseFlat;
  final String street;
  final String state;
  final String? landmark;
  final bool isDefault;

  String get streetLine {
    if (houseFlat.trim().isNotEmpty && street.trim().isNotEmpty) {
      return '${houseFlat.trim()}, ${street.trim()}';
    }
    if (houseFlat.trim().isNotEmpty) return houseFlat.trim();
    if (street.trim().isNotEmpty) return street.trim();
    return address.trim();
  }

  String get fullAddress {
    final parts = <String>[
      streetLine,
      city.trim(),
      if (state.trim().isNotEmpty) state.trim(),
      pincode.trim(),
    ];
    if (landmark != null && landmark!.trim().isNotEmpty) {
      parts.add('Near ${landmark!.trim()}');
    }
    return parts.where((p) => p.isNotEmpty).join(', ');
  }

  SavedAddressEntity copyWith({
    String? id,
    String? label,
    String? address,
    String? city,
    String? pincode,
    String? houseFlat,
    String? street,
    String? state,
    String? landmark,
    bool? isDefault,
    bool clearLandmark = false,
  }) {
    return SavedAddressEntity(
      id: id ?? this.id,
      label: label ?? this.label,
      address: address ?? this.address,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      houseFlat: houseFlat ?? this.houseFlat,
      street: street ?? this.street,
      state: state ?? this.state,
      landmark: clearLandmark ? null : (landmark ?? this.landmark),
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [
        id,
        label,
        address,
        city,
        pincode,
        houseFlat,
        street,
        state,
        landmark,
        isDefault,
      ];
}
