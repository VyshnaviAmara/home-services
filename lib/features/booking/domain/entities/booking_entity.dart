import 'package:equatable/equatable.dart';

class BookingEntity extends Equatable {
  const BookingEntity({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.categoryId,
    required this.scheduledDate,
    required this.timeSlot,
    required this.address,
    required this.city,
    required this.pincode,
    required this.estimatedPrice,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String serviceId;
  final String serviceName;
  final String categoryId;
  final String scheduledDate;
  final String timeSlot;
  final String address;
  final String city;
  final String pincode;
  final double estimatedPrice;
  final String status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        serviceId,
        serviceName,
        categoryId,
        scheduledDate,
        timeSlot,
        address,
        city,
        pincode,
        estimatedPrice,
        status,
        createdAt,
      ];
}
