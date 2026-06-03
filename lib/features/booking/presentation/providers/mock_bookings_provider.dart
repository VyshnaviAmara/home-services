import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../services/data/datasources/services_catalog.dart';
import '../../../services/domain/entities/service_entity.dart';
import '../../data/datasources/bookings_mock_data.dart';
import '../../domain/entities/booking_entity.dart';
import '../utils/booking_status_utils.dart';

class MockBookingsNotifier extends Notifier<List<BookingEntity>> {
  @override
  List<BookingEntity> build() {
    return List<BookingEntity>.from(BookingsMockData.seed);
  }

  void cancelBooking(String bookingId) {
    state = [
      for (final booking in state)
        if (booking.id == bookingId)
          booking.copyWith(
            status: AppConstants.statusCancelled,
            trackingStep: 0,
          )
        else
          booking,
    ];
  }

  void rescheduleBooking({
    required String bookingId,
    required String scheduledDate,
    required String timeSlot,
  }) {
    state = [
      for (final booking in state)
        if (booking.id == bookingId)
          booking.copyWith(
            scheduledDate: scheduledDate,
            timeSlot: timeSlot,
          )
        else
          booking,
    ];
  }

  void submitReview({
    required String bookingId,
    required int rating,
    required String review,
  }) {
    state = [
      for (final booking in state)
        if (booking.id == bookingId)
          booking.copyWith(
            userRating: rating,
            userReview: review.trim(),
          )
        else
          booking,
    ];
  }

  void bookAgain(BookingEntity sourceBooking) {
    final now = DateTime.now();
    final scheduled = now.add(const Duration(days: 3));
    final scheduledDate =
        '${scheduled.year.toString().padLeft(4, '0')}-'
        '${scheduled.month.toString().padLeft(2, '0')}-'
        '${scheduled.day.toString().padLeft(2, '0')}';

    ServiceEntity? catalogService;
    for (final service in ServicesCatalog.all) {
      if (service.id == sourceBooking.serviceId) {
        catalogService = service;
        break;
      }
    }

    final newBooking = BookingEntity(
      id: 'mock-${now.millisecondsSinceEpoch}',
      userId: sourceBooking.userId,
      serviceId: sourceBooking.serviceId,
      serviceName: catalogService?.name ?? sourceBooking.serviceName,
      categoryId: sourceBooking.categoryId,
      scheduledDate: scheduledDate,
      timeSlot: sourceBooking.timeSlot,
      address: sourceBooking.address,
      city: sourceBooking.city,
      pincode: sourceBooking.pincode,
      estimatedPrice: catalogService?.price ?? sourceBooking.estimatedPrice,
      status: AppConstants.statusConfirmed,
      trackingStep: 1,
      createdAt: now,
    );

    state = [...state, newBooking];
  }

  BookingEntity? findById(String id) {
    for (final booking in state) {
      if (booking.id == id) return booking;
    }
    return null;
  }
}

final mockBookingsProvider =
    NotifierProvider<MockBookingsNotifier, List<BookingEntity>>(
  MockBookingsNotifier.new,
);

final upcomingBookingsProvider = Provider<List<BookingEntity>>((ref) {
  final bookings = ref.watch(mockBookingsProvider);
  return bookings.where((b) => BookingStatusUtils.isUpcoming(b.status)).toList()
    ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
});

final completedBookingsProvider = Provider<List<BookingEntity>>((ref) {
  final bookings = ref.watch(mockBookingsProvider);
  return bookings
      .where((b) => BookingStatusUtils.isCompleted(b.status))
      .toList()
    ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
});

final cancelledBookingsProvider = Provider<List<BookingEntity>>((ref) {
  final bookings = ref.watch(mockBookingsProvider);
  return bookings
      .where((b) => BookingStatusUtils.isCancelled(b.status))
      .toList()
    ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
});
