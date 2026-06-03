import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';

import '../../../../core/theme/semantic_colors.dart';
class OtpInputField extends StatelessWidget {
  const OtpInputField({
    super.key,
    required this.controller,
    this.onCompleted,
  });

  final TextEditingController controller;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            letterSpacing: 12,
            fontWeight: FontWeight.bold,
          ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(AppConstants.otpLength),
      ],
      decoration: InputDecoration(
        hintText: '• • • • • •',
        hintStyle: TextStyle(
          letterSpacing: 8,
          color: context.semantic.textSecondary.withValues(alpha: 0.5),
        ),
      ),
      onChanged: (value) {
        if (value.length == AppConstants.otpLength) {
          onCompleted?.call();
        }
      },
    );
  }
}
