import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../providers/auth_providers.dart';

class LoginState {
  const LoginState({
    this.isLoading = false,
    this.error,
    this.otpSent = false,
    this.phoneNumber = '',
  });

  final bool isLoading;
  final String? error;
  final bool otpSent;
  final String phoneNumber;

  LoginState copyWith({
    bool? isLoading,
    String? error,
    bool? otpSent,
    String? phoneNumber,
    bool clearError = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      otpSent: otpSent ?? this.otpSent,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}

class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<bool> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, clearError: true, phoneNumber: phone);

    try {
      final repo = await ref.read(authRepositoryFutureProvider.future);
      await repo.sendOtp(phoneNumber: phone);
      state = state.copyWith(isLoading: false, otpSent: true);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to send OTP. Please try again.',
      );
      return false;
    }
  }
}

final loginViewModelProvider =
    NotifierProvider<LoginViewModel, LoginState>(LoginViewModel.new);
