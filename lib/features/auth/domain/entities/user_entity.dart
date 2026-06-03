import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.phoneNumber,
    this.profileComplete = false,
  });

  final String id;
  final String phoneNumber;
  final bool profileComplete;

  @override
  List<Object?> get props => [id, phoneNumber, profileComplete];
}
