import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/booking_flow_provider.dart';
import '../widgets/booking_summary_card.dart';

import '../../../../core/theme/semantic_colors.dart';
class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);
    final service = flow.service;
    final profile = flow.profile;

    if (service == null || profile == null || !flow.canProceedToConfirm) {
      return Scaffold(
        appBar: AppBar(title: const Text('Confirm Booking')),
        body: const Center(child: Text('Booking details incomplete')),
      );
    }

    Future<void> confirm() async {
      final id = await ref.read(bookingFlowProvider.notifier).confirmBooking();
      if (!context.mounted) return;

      if (id != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed successfully!')),
        );
        context.go(RoutePaths.bookings);
      } else {
        final error = ref.read(bookingFlowProvider).error;
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review your booking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.semantic.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please verify the details below before confirming.',
              style: TextStyle(color: context.semantic.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            BookingSummaryCard(
              serviceName: service.name,
              dateLabel: flow.formattedDate,
              timeSlot: flow.selectedTimeSlot!,
              address: profile.fullAddress,
              price: service.price,
            ),
            if (flow.error != null) ...[
              const SizedBox(height: 16),
              Text(flow.error!, style: TextStyle(color: AppColors.error)),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: PrimaryButton(
            label: 'Confirm Booking',
            isLoading: flow.isLoading,
            onPressed: confirm,
          ),
        ),
      ),
    );
  }
}
