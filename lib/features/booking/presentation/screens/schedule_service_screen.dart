import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../core/booking_time_slots.dart';
import '../providers/booking_flow_provider.dart';
import '../widgets/booking_summary_card.dart';
import '../widgets/date_picker_strip.dart';
import '../widgets/time_slot_grid.dart';

class ScheduleServiceScreen extends ConsumerWidget {
  const ScheduleServiceScreen({super.key});

  List<DateTime> _availableDates() {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    return List.generate(14, (i) => start.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);
    final service = flow.service;

    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Schedule Service')),
        body: const Center(child: Text('No service selected')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            Text(
              'Select date',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            DatePickerStrip(
              dates: _availableDates(),
              selectedDate: flow.selectedDate,
              onDateSelected: ref.read(bookingFlowProvider.notifier).selectDate,
            ),
            const SizedBox(height: 28),
            Text(
              'Select time slot',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            TimeSlotGrid(
              slots: BookingTimeSlots.slots,
              selectedSlot: flow.selectedTimeSlot,
              onSlotSelected: ref.read(bookingFlowProvider.notifier).selectTimeSlot,
            ),
            if (flow.canProceedToConfirm) ...[
              const SizedBox(height: 28),
              const Text(
                'Booking summary',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              BookingSummaryCard(
                serviceName: service.name,
                dateLabel: flow.formattedDate,
                timeSlot: flow.selectedTimeSlot!,
                address: flow.profile!.fullAddress,
                price: service.price,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: PrimaryButton(
            label: 'Continue',
            enabled: flow.canProceedToConfirm,
            onPressed: flow.canProceedToConfirm
                ? () => context.push(RoutePaths.bookingConfirm)
                : null,
          ),
        ),
      ),
    );
  }
}
