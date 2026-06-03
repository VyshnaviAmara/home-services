import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

import '../../../../core/theme/semantic_colors.dart';
enum BookingsEmptyType { upcoming, completed, cancelled }

class EmptyBookingsView extends StatelessWidget {
  const EmptyBookingsView({super.key, required this.type});

  final BookingsEmptyType type;

  ({IconData icon, String title, String subtitle}) get _content {
    return switch (type) {
      BookingsEmptyType.upcoming => (
          icon: Icons.event_available_outlined,
          title: 'No upcoming bookings',
          subtitle: 'Book a service from the home screen to schedule your next visit.',
        ),
      BookingsEmptyType.completed => (
          icon: Icons.task_alt_outlined,
          title: 'No completed bookings',
          subtitle: 'Finished services will appear here once your bookings are done.',
        ),
      BookingsEmptyType.cancelled => (
          icon: Icons.event_busy_outlined,
          title: 'No cancelled bookings',
          subtitle: 'Bookings you cancel will be listed here for your reference.',
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _content;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.semantic.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(content.icon, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.semantic.textPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              content.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: context.semantic.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
