import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final String status;

  static String labelFor(String status) {
    return switch (status) {
      AppConstants.statusPending => 'Pending',
      AppConstants.statusConfirmed => 'Confirmed',
      AppConstants.statusInProgress => 'In Progress',
      AppConstants.statusCompleted => 'Completed',
      AppConstants.statusCancelled => 'Cancelled',
      _ => status,
    };
  }

  static Color colorFor(String status) {
    return switch (status) {
      AppConstants.statusConfirmed => AppColors.success,
      AppConstants.statusInProgress => AppColors.warning,
      AppConstants.statusCompleted => AppColors.primary,
      AppConstants.statusCancelled => AppColors.error,
      AppConstants.statusPending => AppColors.textSecondary,
      _ => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    final label = labelFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: color,
        ),
      ),
    );
  }
}
