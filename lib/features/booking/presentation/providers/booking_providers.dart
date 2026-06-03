import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_providers.dart';
import '../../data/datasources/booking_remote_datasource.dart';
import '../../data/repositories/booking_repository_impl.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/repositories/booking_repository.dart';

final bookingRemoteDatasourceProvider = Provider<BookingRemoteDatasource>((ref) {
  return BookingRemoteDatasource(ref.watch(firestoreProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(ref.watch(bookingRemoteDatasourceProvider));
});

/// Uses [FirebaseAuth.currentUser] so the stream is tied to the signed-in uid,
/// not a possibly-null [authStateProvider] snapshot during loading.
final userBookingsProvider = StreamProvider<List<BookingEntity>>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) {
    return Stream.value(const []);
  }
  return ref.watch(bookingRepositoryProvider).watchUserBookings(user.uid);
});
