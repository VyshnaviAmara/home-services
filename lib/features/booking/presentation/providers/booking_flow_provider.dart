import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/firebase_providers.dart';
import '../../../profile/domain/entities/user_profile_entity.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../services/domain/entities/service_entity.dart';
import '../../../services/presentation/providers/services_providers.dart';
import '../../domain/entities/booking_entity.dart';
import 'booking_providers.dart';

class BookingFlowState {
  const BookingFlowState({
    this.service,
    this.profile,
    this.selectedDate,
    this.selectedTimeSlot,
    this.isLoading = false,
    this.error,
  });

  final ServiceEntity? service;
  final UserProfileEntity? profile;
  final DateTime? selectedDate;
  final String? selectedTimeSlot;
  final bool isLoading;
  final String? error;

  bool get canProceedToConfirm =>
      service != null &&
      profile != null &&
      selectedDate != null &&
      selectedTimeSlot != null;

  String get formattedDate =>
      selectedDate != null ? DateFormat('EEE, d MMM yyyy').format(selectedDate!) : '';

  BookingFlowState copyWith({
    ServiceEntity? service,
    UserProfileEntity? profile,
    DateTime? selectedDate,
    String? selectedTimeSlot,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return BookingFlowState(
      service: service ?? this.service,
      profile: profile ?? this.profile,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class BookingFlowNotifier extends Notifier<BookingFlowState> {
  @override
  BookingFlowState build() => const BookingFlowState();

  Future<void> startBooking(String serviceId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final service = await ref.read(servicesRepositoryProvider).getServiceById(serviceId);
      final user = ref.read(firebaseAuthProvider).currentUser;
      UserProfileEntity? profile;
      if (user != null) {
        profile = await ref.read(profileRepositoryProvider).getProfile(user.uid);
      }
      state = BookingFlowState(
        service: service,
        profile: profile,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not start booking. Please try again.',
      );
    }
  }

  void setProfile(UserProfileEntity profile) {
    state = state.copyWith(profile: profile);
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void selectTimeSlot(String slot) {
    state = state.copyWith(selectedTimeSlot: slot);
  }

  void reset() {
    state = const BookingFlowState();
  }

  Future<String?> confirmBooking() async {
    if (!state.canProceedToConfirm) return null;

    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final service = state.service!;
      final profile = state.profile!;
      final dateStr = DateFormat('yyyy-MM-dd').format(state.selectedDate!);

      final booking = BookingEntity(
        id: '',
        userId: user.uid,
        serviceId: service.id,
        serviceName: service.name,
        categoryId: service.categoryId,
        scheduledDate: dateStr,
        timeSlot: state.selectedTimeSlot!,
        address: profile.address,
        city: profile.city,
        pincode: profile.pincode,
        estimatedPrice: service.price,
        status: AppConstants.statusConfirmed,
        createdAt: DateTime.now(),
      );

      final bookingId = await ref.read(bookingRepositoryProvider).createBooking(booking);
      ref.invalidate(userBookingsProvider);
      reset();
      return bookingId;
    } on FirebaseException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message ?? 'Failed to confirm booking (${e.code}).',
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to confirm booking. Check Firestore rules and try again.',
      );
      return null;
    }
  }
}

final bookingFlowProvider =
    NotifierProvider<BookingFlowNotifier, BookingFlowState>(BookingFlowNotifier.new);
