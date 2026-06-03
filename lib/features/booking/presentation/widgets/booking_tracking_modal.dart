import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/semantic_colors.dart';
import '../../domain/entities/booking_entity.dart';
import '../utils/booking_status_utils.dart';

class BookingTrackingModal extends StatelessWidget {
  const BookingTrackingModal({
    super.key,
    required this.booking,
    this.liveMode = false,
  });

  final BookingEntity booking;
  final bool liveMode;

  static const _steps = [
    'Booking Confirmed',
    'Professional Assigned',
    'Professional On The Way',
    'Service Started',
    'Service Completed',
  ];

  static Future<void> show(
    BuildContext context, {
    required BookingEntity booking,
    bool liveMode = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => BookingTrackingModal(
        booking: booking,
        liveMode: liveMode,
      ),
    );
  }

  int _activeStep() {
    if (booking.trackingStep > 0) return booking.trackingStep;
    return BookingStatusUtils.defaultTrackingStep(booking.status);
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final activeStep = _activeStep();

    final title = liveMode ? 'Live Status' : 'Track Service';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: semantic.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                booking.serviceName,
                style: TextStyle(
                  fontSize: 14,
                  color: semantic.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              ...List.generate(_steps.length, (index) {
                final stepNumber = index + 1;
                final isComplete = stepNumber < activeStep;
                final isActive = stepNumber == activeStep;
                final isLast = index == _steps.length - 1;

                return _TimelineStep(
                  title: _steps[index],
                  isComplete: isComplete,
                  isActive: isActive,
                  isLast: isLast,
                );
              }),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.isComplete,
    required this.isActive,
    required this.isLast,
  });

  final String title;
  final bool isComplete;
  final bool isActive;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final icon = isComplete
        ? Icons.check_circle
        : isActive
            ? Icons.radio_button_checked
            : Icons.radio_button_off;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: isComplete || isActive
                    ? AppColors.primary
                    : semantic.textSecondary,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isComplete ? AppColors.primary : semantic.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isComplete || isActive
                      ? semantic.textPrimary
                      : semantic.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
