import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/primary_button.dart';
import '../viewmodels/otp_viewmodel.dart';
import '../widgets/otp_input_field.dart';

import '../../../../core/theme/semantic_colors.dart';
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  Timer? _resendTimer;
  int _resendSeconds = 30;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final otpError = Validators.otp(_otpController.text);
    if (otpError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(otpError)));
      return;
    }

    final success =
        await ref.read(otpViewModelProvider.notifier).verifyOtp(_otpController.text.trim());

    if (success && mounted) {
      context.go(RoutePaths.home);
    }
  }

  Future<void> _resendOtp() async {
    if (_resendSeconds > 0) return;

    final success = await ref
        .read(otpViewModelProvider.notifier)
        .resendOtp(widget.phoneNumber);

    if (success) {
      _startResendTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent again')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final otpState = ref.watch(otpViewModelProvider);
    final maskedPhone = widget.phoneNumber.length >= 4
        ? '******${widget.phoneNumber.substring(widget.phoneNumber.length - 4)}'
        : widget.phoneNumber;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Verify OTP',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SizedBox(height: 8),
                Text(
                  'Enter the 6-digit code sent to +91 $maskedPhone',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.semantic.textSecondary,
                      ),
                ),
                const SizedBox(height: 40),
                OtpInputField(
                  controller: _otpController,
                  onCompleted: _verifyOtp,
                ),
                if (otpState.error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    otpState.error!,
                    style: TextStyle(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Verify & Continue',
                  isLoading: otpState.isLoading,
                  onPressed: _verifyOtp,
                ),
                const SizedBox(height: 24),
                Center(
                  child: TextButton(
                    onPressed: _resendSeconds > 0 ? null : _resendOtp,
                    child: Text(
                      _resendSeconds > 0
                          ? 'Resend OTP in ${_resendSeconds}s'
                          : 'Resend OTP',
                      style: TextStyle(
                        color: _resendSeconds > 0
                            ? context.semantic.textSecondary
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
          ),
        ),
      ),
    );
  }
}
