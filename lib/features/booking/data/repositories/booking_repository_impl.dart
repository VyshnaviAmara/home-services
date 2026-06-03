import '../../domain/entities/booking_entity.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';
import '../models/booking_model.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._remote);

  final BookingRemoteDatasource _remote;

  @override
  Future<String> createBooking(BookingEntity booking) async {
    final model = BookingModel(
      id: booking.id,
      userId: booking.userId,
      serviceId: booking.serviceId,
      serviceName: booking.serviceName,
      categoryId: booking.categoryId,
      scheduledDate: booking.scheduledDate,
      timeSlot: booking.timeSlot,
      address: booking.address,
      city: booking.city,
      pincode: booking.pincode,
      estimatedPrice: booking.estimatedPrice,
      status: booking.status,
      createdAt: booking.createdAt,
    );
    return _remote.createBooking(model);
  }

  @override
  Future<List<BookingEntity>> getUserBookings(String userId) {
    return _remote.getUserBookings(userId);
  }

  @override
  Stream<List<BookingEntity>> watchUserBookings(String userId) {
    return _remote.watchUserBookings(userId);
  }
}
