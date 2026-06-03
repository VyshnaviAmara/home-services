import 'package:equatable/equatable.dart';

/// Saved service address (primary address from user profile).
class SavedAddressEntity extends Equatable {
  const SavedAddressEntity({
    required this.id,
    required this.label,
    required this.address,
    required this.city,
    required this.pincode,
    this.landmark,
    this.isDefault = true,
  });

  final String id;
  final String label;
  final String address;
  final String city;
  final String pincode;
  final String? landmark;
  final bool isDefault;

  String get fullAddress {
    final parts = [address, city, pincode];
    if (landmark != null && landmark!.trim().isNotEmpty) {
      parts.add('Near ${landmark!.trim()}');
    }
    return parts.join(', ');
  }

  @override
  List<Object?> get props => [id, label, address, city, pincode, landmark, isDefault];
}
