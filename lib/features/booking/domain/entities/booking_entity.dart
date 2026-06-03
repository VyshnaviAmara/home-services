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
    this.trackingStep = 0,
    this.userRating,
    this.userReview,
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
  final int trackingStep;
  final int? userRating;
  final String? userReview;

  BookingEntity copyWith({
    String? scheduledDate,
    String? timeSlot,
    String? status,
    int? trackingStep,
    int? userRating,
    String? userReview,
    bool clearReview = false,
  }) {
    return BookingEntity(
      id: id,
      userId: userId,
      serviceId: serviceId,
      serviceName: serviceName,
      categoryId: categoryId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      timeSlot: timeSlot ?? this.timeSlot,
      address: address,
      city: city,
      pincode: pincode,
      estimatedPrice: estimatedPrice,
      status: status ?? this.status,
      createdAt: createdAt,
      trackingStep: trackingStep ?? this.trackingStep,
      userRating: clearReview ? null : (userRating ?? this.userRating),
      userReview: clearReview ? null : (userReview ?? this.userReview),
    );
  }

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
        trackingStep,
        userRating,
        userReview,
      ];
}
