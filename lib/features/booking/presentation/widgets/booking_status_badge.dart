import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../utils/booking_status_utils.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final String status;

  static String labelFor(String status) => BookingStatusUtils.displayLabel(status);

  static Color colorFor(String status) {
    if (BookingStatusUtils.isInProgress(status)) {
      return AppColors.warning;
    }
    if (BookingStatusUtils.isCompleted(status)) {
      return AppColors.primary;
    }
    if (BookingStatusUtils.isCancelled(status)) {
      return AppColors.error;
    }
    if (BookingStatusUtils.isUpcoming(status)) {
      return AppColors.success;
    }
    return AppColors.textSecondary;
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
