import '../entities/booking_entity.dart';

abstract class BookingRepository {
  Future<String> createBooking(BookingEntity booking);
  Future<List<BookingEntity>> getUserBookings(String userId);
  Stream<List<BookingEntity>> watchUserBookings(String userId);
}
