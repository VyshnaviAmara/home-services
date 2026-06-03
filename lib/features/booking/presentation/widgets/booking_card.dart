import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/booking_entity.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});

  final BookingEntity booking;

  Color _statusColor(String status) {
    return switch (status) {
      AppConstants.statusConfirmed => AppColors.success,
      AppConstants.statusInProgress => AppColors.warning,
      AppConstants.statusCompleted => AppColors.primary,
      AppConstants.statusCancelled => AppColors.error,
      _ => AppColors.textSecondary,
    };
  }

  String _statusLabel(String status) {
    return switch (status) {
      AppConstants.statusPending => 'Pending',
      AppConstants.statusConfirmed => 'Confirmed',
      AppConstants.statusInProgress => 'In Progress',
      AppConstants.statusCompleted => 'Completed',
      AppConstants.statusCancelled => 'Cancelled',
      _ => status,
    };
  }

  String _formatScheduledDate() {
    final parsed = DateTime.tryParse(booking.scheduledDate);
    if (parsed == null) return booking.scheduledDate;
    return DateFormat('EEE, d MMM yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(booking.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.serviceName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(booking.status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.calendar_today_outlined, text: _formatScheduledDate()),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.schedule_outlined, text: booking.timeSlot),
          const SizedBox(height: 6),
          _InfoRow(
            icon: Icons.location_on_outlined,
            text: '${booking.address}, ${booking.city} - ${booking.pincode}',
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Formatters.currency(booking.estimatedPrice),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 16,
                ),
              ),
              Text(
                DateFormat('d MMM').format(booking.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
