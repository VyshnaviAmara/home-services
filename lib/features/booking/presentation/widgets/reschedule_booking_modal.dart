import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/semantic_colors.dart';
import '../../core/booking_time_slots.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/mock_bookings_provider.dart';
import 'date_picker_strip.dart';
import 'time_slot_grid.dart';

class RescheduleBookingModal extends ConsumerStatefulWidget {
  const RescheduleBookingModal({super.key, required this.booking});

  final BookingEntity booking;

  static Future<void> show(BuildContext context, BookingEntity booking) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: RescheduleBookingModal(booking: booking),
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: RescheduleBookingModal(booking: booking),
        ),
      ),
    );
  }

  @override
  ConsumerState<RescheduleBookingModal> createState() =>
      _RescheduleBookingModalState();
}

class _RescheduleBookingModalState extends ConsumerState<RescheduleBookingModal> {
  late DateTime? _selectedDate;
  late String? _selectedSlot;

  List<DateTime> get _dates {
    final today = DateTime.now();
    return List.generate(14, (index) {
      return DateTime(today.year, today.month, today.day + index);
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.tryParse(widget.booking.scheduledDate);
    _selectedSlot = widget.booking.timeSlot;
  }

  void _save() {
    if (_selectedDate == null || _selectedSlot == null) return;

    ref.read(mockBookingsProvider.notifier).rescheduleBooking(
          bookingId: widget.booking.id,
          scheduledDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
          timeSlot: _selectedSlot!,
        );

    Navigator.of(context).pop();
    _showSuccess(context, 'Booking rescheduled successfully.');
  }

  void _showSuccess(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
        title: const Text('Success'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reschedule Booking',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: semantic.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.booking.serviceName,
            style: TextStyle(
              fontSize: 14,
              color: semantic.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Select Date',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: semantic.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          DatePickerStrip(
            dates: _dates,
            selectedDate: _selectedDate,
            onDateSelected: (date) => setState(() => _selectedDate = date),
          ),
          const SizedBox(height: 20),
          Text(
            'Select Time Slot',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: semantic.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          TimeSlotGrid(
            slots: BookingTimeSlots.slots,
            selectedSlot: _selectedSlot,
            onSlotSelected: (slot) => setState(() => _selectedSlot = slot),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed:
                      _selectedDate != null && _selectedSlot != null ? _save : null,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
