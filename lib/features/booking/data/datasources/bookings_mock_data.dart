import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/booking_entity.dart';

/// Static mock bookings for UI development (Firestore not wired yet).
class BookingsMockData {
  BookingsMockData._();

  static final DateTime _now = DateTime(2026, 6, 2);

  static const _userId = 'mock-user-001';

  static List<BookingEntity> get seed => [
        BookingEntity(
          id: 'mock-1',
          userId: _userId,
          serviceId: 'ac-service-check',
          serviceName: 'AC Service & Repair',
          categoryId: 'ac',
          scheduledDate: '2026-06-08',
          timeSlot: '10:00 AM – 12:00 PM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 599,
          status: AppConstants.statusConfirmed,
          trackingStep: 2,
          createdAt: _now.subtract(const Duration(days: 1)),
        ),
        BookingEntity(
          id: 'mock-2',
          userId: _userId,
          serviceId: 'home-deep-clean',
          serviceName: 'Deep Home Cleaning',
          categoryId: 'cleaning',
          scheduledDate: '2026-06-12',
          timeSlot: '2:00 PM – 5:00 PM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 2499,
          status: AppConstants.statusPending,
          trackingStep: 1,
          createdAt: _now.subtract(const Duration(hours: 6)),
        ),
        BookingEntity(
          id: 'mock-3',
          userId: _userId,
          serviceId: 'tap-repair',
          serviceName: 'Tap & Leak Repair',
          categoryId: 'plumbing',
          scheduledDate: '2026-06-15',
          timeSlot: '9:00 AM – 11:00 AM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 349,
          status: AppConstants.statusInProgress,
          trackingStep: 4,
          createdAt: _now.subtract(const Duration(days: 2)),
        ),
        BookingEntity(
          id: 'mock-4',
          userId: _userId,
          serviceId: 'salon-at-home',
          serviceName: 'Salon at Home for Her',
          categoryId: 'beauty',
          scheduledDate: '2026-05-20',
          timeSlot: '11:00 AM – 1:00 PM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 1299,
          status: AppConstants.statusCompleted,
          trackingStep: 5,
          createdAt: _now.subtract(const Duration(days: 14)),
        ),
        BookingEntity(
          id: 'mock-5',
          userId: _userId,
          serviceId: 'switch-repair',
          serviceName: 'Switch & Wiring Fix',
          categoryId: 'electrician',
          scheduledDate: '2026-04-10',
          timeSlot: '4:00 PM – 6:00 PM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 449,
          status: AppConstants.statusCompleted,
          trackingStep: 5,
          userRating: 5,
          userReview: 'Quick and professional wiring fix.',
          createdAt: _now.subtract(const Duration(days: 45)),
        ),
        BookingEntity(
          id: 'mock-6',
          userId: _userId,
          serviceId: 'cockroach',
          serviceName: 'Cockroach & Ant Treatment',
          categoryId: 'pest',
          scheduledDate: '2026-05-05',
          timeSlot: '10:00 AM – 12:00 PM',
          address: '42 Park Street',
          city: 'Mumbai',
          pincode: '400001',
          estimatedPrice: 899,
          status: AppConstants.statusCancelled,
          createdAt: _now.subtract(const Duration(days: 28)),
        ),
      ];

  @Deprecated('Use mockBookingsProvider via Riverpod')
  static List<BookingEntity> get all => seed;

  static List<BookingEntity> upcoming(List<BookingEntity> bookings) {
    return bookings.where((b) {
      return b.status == AppConstants.statusPending ||
          b.status == AppConstants.statusConfirmed ||
          b.status == AppConstants.statusInProgress;
    }).toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
  }

  static List<BookingEntity> completed(List<BookingEntity> bookings) {
    return bookings
        .where((b) => b.status == AppConstants.statusCompleted)
        .toList()
      ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
  }

  static List<BookingEntity> cancelled(List<BookingEntity> bookings) {
    return bookings
        .where((b) => b.status == AppConstants.statusCancelled)
        .toList()
      ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
  }
}
