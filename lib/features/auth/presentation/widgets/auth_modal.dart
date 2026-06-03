import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/services/firebase_providers.dart';
import '../viewmodels/login_viewmodel.dart';
import '../viewmodels/otp_viewmodel.dart';
import 'otp_input_field.dart';
import 'phone_input_field.dart';

import '../../../../core/theme/semantic_colors.dart';
enum _AuthModalStep { phone, otp }

class AuthModal extends ConsumerStatefulWidget {
  const AuthModal({super.key});

  @override
  ConsumerState<AuthModal> createState() => _AuthModalState();
}

class _AuthModalState extends ConsumerState<AuthModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  _AuthModalStep _step = _AuthModalStep.phone;
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  Timer? _resendTimer;
  int _resendSeconds = 30;
  String _phoneNumber = '';
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _cancelResendTimer();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    if (!mounted) return;
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds == 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _cancelResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  Future<void> _sendOtp() async {
    final phoneError = Validators.phoneNumber(_phoneController.text);
    if (phoneError != null) {
      setState(() => _validationError = phoneError);
      return;
    }

    setState(() => _validationError = null);
    final phone = _phoneController.text.trim();
    final success = await ref.read(loginViewModelProvider.notifier).sendOtp(phone);

    if (!mounted) return;

    // Instant/auto verification signs in without an OTP step.
    if (ref.read(firebaseAuthProvider).currentUser != null) {
      _cancelResendTimer();
      return;
    }

    if (success) {
      setState(() {
        _phoneNumber = phone;
        _step = _AuthModalStep.otp;
        _otpController.clear();
        _validationError = null;
      });
      _startResendTimer();
    }
  }

  void _backToPhone() {
    _cancelResendTimer();
    setState(() {
      _step = _AuthModalStep.phone;
      _otpController.clear();
    });
  }

  Future<void> _verifyOtp() async {
    final otpError = Validators.otp(_otpController.text);
    if (otpError != null) {
      setState(() => _validationError = otpError);
      return;
    }

    setState(() => _validationError = null);
    await ref.read(otpViewModelProvider.notifier).verifyOtp(_otpController.text.trim());
  }

  Future<void> _resendOtp() async {
    if (_resendSeconds > 0) return;

    final success =
        await ref.read(otpViewModelProvider.notifier).resendOtp(_phoneNumber);

    if (success && mounted) {
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent again')),
      );
    }
  }

  double _modalMaxWidth(double screenWidth) {
    if (screenWidth >= 1024) return 420;
    if (screenWidth >= 600) return 400;
    return screenWidth * 0.92;
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginViewModelProvider);
    final otpState = ref.watch(otpViewModelProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _modalMaxWidth(screenWidth)),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: BoxDecoration(
                color: context.semantic.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _step == _AuthModalStep.phone
                      ? _PhoneStep(
                          key: const ValueKey('phone'),
                          phoneController: _phoneController,
                          loginState: loginState,
                          validationError: _validationError,
                          onSendOtp: _sendOtp,
                        )
                      : _OtpStep(
                          key: const ValueKey('otp'),
                          phoneNumber: _phoneNumber,
                          otpController: _otpController,
                          otpState: otpState,
                          validationError: _validationError,
                          resendSeconds: _resendSeconds,
                          onVerify: _verifyOtp,
                          onResend: _resendOtp,
                          onBack: _backToPhone,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneStep extends StatelessWidget {
  const _PhoneStep({
    super.key,
    required this.phoneController,
    required this.loginState,
    required this.validationError,
    required this.onSendOtp,
  });

  final TextEditingController phoneController;
  final LoginState loginState;
  final String? validationError;
  final VoidCallback onSendOtp;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AuthLogo(),
        const SizedBox(height: 20),
        Text(
          'Welcome to ${AppConstants.appName}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.semantic.textPrimary,
              ),
        ),
        SizedBox(height: 8),
        Text(
          'Sign in with your mobile number to book services',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.semantic.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 28),
        PhoneInputField(
          controller: phoneController,
          onSubmitted: onSendOtp,
        ),
        if (validationError != null) ...[
          const SizedBox(height: 12),
          Text(
            validationError!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        if (loginState.error != null) ...[
          const SizedBox(height: 12),
          Text(
            loginState.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Send OTP',
          isLoading: loginState.isLoading,
          onPressed: onSendOtp,
        ),
        const SizedBox(height: 16),
        Text(
          'By continuing, you agree to our Terms of Service and Privacy Policy.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.semantic.textSecondary,
              ),
        ),
      ],
    );
  }
}

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    super.key,
    required this.phoneNumber,
    required this.otpController,
    required this.otpState,
    required this.validationError,
    required this.resendSeconds,
    required this.onVerify,
    required this.onResend,
    required this.onBack,
  });

  final String phoneNumber;
  final TextEditingController otpController;
  final OtpState otpState;
  final String? validationError;
  final int resendSeconds;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final maskedPhone = phoneNumber.length >= 4
        ? '******${phoneNumber.substring(phoneNumber.length - 4)}'
        : phoneNumber;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            // tooltip: 'Change number',
            style: IconButton.styleFrom(
              backgroundColor: context.semantic.primaryLight,
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Verify OTP',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        SizedBox(height: 8),
        Text(
          'Enter the 6-digit code sent to ${AppConstants.defaultCountryCode} $maskedPhone',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.semantic.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 28),
        OtpInputField(
          controller: otpController,
          onCompleted: onVerify,
        ),
        if (validationError != null) ...[
          const SizedBox(height: 12),
          Text(
            validationError!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        if (otpState.error != null) ...[
          const SizedBox(height: 12),
          Text(
            otpState.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Verify & Continue',
          isLoading: otpState.isLoading,
          onPressed: onVerify,
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: resendSeconds > 0 ? null : onResend,
            child: Text(
              resendSeconds > 0
                  ? 'Resend OTP in ${resendSeconds}s'
                  : 'Resend OTP',
              style: TextStyle(
                color: resendSeconds > 0 ? context.semantic.textSecondary : AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: context.semantic.primaryLight,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.home_repair_service_rounded,
          size: 36,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
