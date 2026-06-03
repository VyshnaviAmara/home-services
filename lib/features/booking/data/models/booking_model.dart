import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  const BookingModel({
    required super.id,
    required super.userId,
    required super.serviceId,
    required super.serviceName,
    required super.categoryId,
    required super.scheduledDate,
    required super.timeSlot,
    required super.address,
    required super.city,
    required super.pincode,
    required super.estimatedPrice,
    required super.status,
    required super.createdAt,
  });

  factory BookingModel.fromFirestore(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    DateTime parsedCreated;
    if (createdAt is Timestamp) {
      parsedCreated = createdAt.toDate();
    } else if (createdAt is String) {
      parsedCreated = DateTime.tryParse(createdAt) ?? DateTime.now();
    } else {
      parsedCreated = DateTime.now();
    }

    return BookingModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      serviceId: data['serviceId'] as String? ?? '',
      serviceName: data['serviceName'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      scheduledDate: data['scheduledDate'] as String? ?? '',
      timeSlot: data['timeSlot'] as String? ?? '',
      address: data['address'] as String? ?? '',
      city: data['city'] as String? ?? '',
      pincode: data['pincode'] as String? ?? '',
      estimatedPrice: (data['estimatedPrice'] as num?)?.toDouble() ?? 0,
      status: data['status'] as String? ?? AppConstants.statusPending,
      createdAt: parsedCreated,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'categoryId': categoryId,
      'scheduledDate': scheduledDate,
      'timeSlot': timeSlot,
      'address': address,
      'city': city,
      'pincode': pincode,
      'estimatedPrice': estimatedPrice,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
