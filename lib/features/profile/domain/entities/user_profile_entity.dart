import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  const UserProfileEntity({
    required this.fullName,
    required this.address,
    required this.city,
    required this.pincode,
    this.landmark,
    this.isComplete = false,
  });

  final String fullName;
  final String address;
  final String city;
  final String pincode;
  final String? landmark;
  final bool isComplete;

  String get fullAddress {
    final parts = [address, city, pincode];
    if (landmark != null && landmark!.trim().isNotEmpty) {
      parts.add('Near ${landmark!.trim()}');
    }
    return parts.join(', ');
  }

  @override
  List<Object?> get props => [fullName, address, city, pincode, landmark, isComplete];
}
