import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/primary_button.dart';
import '../viewmodels/login_viewmodel.dart';
import '../widgets/phone_input_field.dart';

import '../../../../core/theme/semantic_colors.dart';
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phoneError = Validators.phoneNumber(_phoneController.text);
    if (phoneError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(phoneError)));
      return;
    }

    final phone = _phoneController.text.trim();
    final success = await ref.read(loginViewModelProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      context.push(RoutePaths.otp, extra: phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginViewModelProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.semantic.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.home_repair_service_rounded,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Welcome to Home Services',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.semantic.textPrimary,
                      ),
                ),
                SizedBox(height: 8),
                Text(
                  'Enter your mobile number to continue. We\'ll send you a one-time password.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.semantic.textSecondary,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 40),
                PhoneInputField(
                  controller: _phoneController,
                  onSubmitted: _sendOtp,
                ),
                if (loginState.error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    loginState.error!,
                    style: TextStyle(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Send OTP',
                  isLoading: loginState.isLoading,
                  onPressed: _sendOtp,
                ),
                const SizedBox(height: 24),
                Text(
                  'By continuing, you agree to our Terms of Service and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.semantic.textSecondary,
                      ),
                ),
              ],
          ),
        ),
      ),
    );
  }
}
