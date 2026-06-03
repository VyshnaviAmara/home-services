import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/bookings_mock_data.dart';
import '../../domain/entities/booking_entity.dart';

/// Mock bookings for the Bookings page UI (replace with Firestore later).
final mockBookingsProvider = Provider<List<BookingEntity>>(
  (ref) => BookingsMockData.all,
);

final upcomingBookingsProvider = Provider<List<BookingEntity>>((ref) {
  return BookingsMockData.upcoming(ref.watch(mockBookingsProvider));
});

final completedBookingsProvider = Provider<List<BookingEntity>>((ref) {
  return BookingsMockData.completed(ref.watch(mockBookingsProvider));
});

final cancelledBookingsProvider = Provider<List<BookingEntity>>((ref) {
  return BookingsMockData.cancelled(ref.watch(mockBookingsProvider));
});
