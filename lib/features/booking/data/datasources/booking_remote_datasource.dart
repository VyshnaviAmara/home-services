import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/booking_model.dart';

class BookingRemoteDatasource {
  BookingRemoteDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(AppConstants.bookingsCollection);

  Future<String> createBooking(BookingModel booking) async {
    final doc = await _bookings.add(booking.toCreateMap());
    return doc.id;
  }

  /// Query by userId only (no composite index). Sort newest first in app.
  Query<Map<String, dynamic>> _userBookingsQuery(String userId) {
    return _bookings.where('userId', isEqualTo: userId);
  }

  List<BookingModel> _parseAndSort(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final list = snapshot.docs
        .map((d) => BookingModel.fromFirestore(d.id, d.data()))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<List<BookingModel>> getUserBookings(String userId) async {
    final snapshot = await _userBookingsQuery(userId).get();
    return _parseAndSort(snapshot);
  }

  Stream<List<BookingModel>> watchUserBookings(String userId) {
    return _userBookingsQuery(userId).snapshots().map(_parseAndSort);
  }
}
