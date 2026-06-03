import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../providers/auth_providers.dart';

class OtpState {
  const OtpState({
    this.isLoading = false,
    this.error,
    this.isVerified = false,
  });

  final bool isLoading;
  final String? error;
  final bool isVerified;

  OtpState copyWith({
    bool? isLoading,
    String? error,
    bool? isVerified,
    bool clearError = false,
  }) {
    return OtpState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class OtpViewModel extends Notifier<OtpState> {
  @override
  OtpState build() => const OtpState();

  Future<bool> verifyOtp(String otp) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repo = await ref.read(authRepositoryFutureProvider.future);
      await repo.verifyOtp(verificationId: '', otp: otp);
      state = state.copyWith(isLoading: false, isVerified: true);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Verification failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> resendOtp(String phone) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = await ref.read(authRepositoryFutureProvider.future);
      await repo.sendOtp(phoneNumber: phone);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Could not resend OTP.');
      return false;
    }
  }
}

final otpViewModelProvider =
    NotifierProvider<OtpViewModel, OtpState>(OtpViewModel.new);
