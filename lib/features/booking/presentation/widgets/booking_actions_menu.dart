import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/semantic_colors.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/mock_bookings_provider.dart';
import '../utils/booking_status_utils.dart';
import 'book_again_modal.dart';
import 'booking_details_modal.dart';
import 'booking_tracking_modal.dart';
import 'reschedule_booking_modal.dart';
import 'review_modal.dart';

enum BookingAction {
  liveStatus,
  reschedule,
  cancelBooking,
  rateReview,
  viewInvoice,
  viewDetails,
  bookAgain,
  contactProfessional,
  contactSupport,
}

class BookingActionsMenu extends ConsumerWidget {
  const BookingActionsMenu({super.key, required this.booking});

  final BookingEntity booking;

  static bool _isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  List<BookingAction> _actionsForStatus() {
    if (BookingStatusUtils.isInProgress(booking.status)) {
      return [
        BookingAction.liveStatus,
        BookingAction.contactProfessional,
        BookingAction.contactSupport,
      ];
    }
    if (BookingStatusUtils.isCompleted(booking.status)) {
      return [
        BookingAction.rateReview,
        BookingAction.viewInvoice,
        BookingAction.bookAgain,
        BookingAction.contactSupport,
      ];
    }
    if (BookingStatusUtils.isCancelled(booking.status)) {
      return [
        BookingAction.viewDetails,
        BookingAction.bookAgain,
        BookingAction.contactSupport,
      ];
    }
    return [
      BookingAction.reschedule,
      BookingAction.cancelBooking,
      BookingAction.contactSupport,
    ];
  }

  String _label(BookingAction action) {
    return switch (action) {
      BookingAction.liveStatus => 'Live Status',
      BookingAction.reschedule => 'Reschedule',
      BookingAction.cancelBooking => 'Cancel Booking',
      BookingAction.rateReview => 'Rate & Review',
      BookingAction.viewInvoice => 'View Invoice',
      BookingAction.viewDetails => 'View Details',
      BookingAction.bookAgain => 'Book Again',
      BookingAction.contactProfessional => 'Contact Professional',
      BookingAction.contactSupport => 'Contact Support',
    };
  }

  IconData _icon(BookingAction action) {
    return switch (action) {
      BookingAction.liveStatus => Icons.location_on_outlined,
      BookingAction.reschedule => Icons.calendar_today_outlined,
      BookingAction.cancelBooking => Icons.cancel_outlined,
      BookingAction.rateReview => Icons.star_outline_rounded,
      BookingAction.viewInvoice => Icons.receipt_long_outlined,
      BookingAction.viewDetails => Icons.receipt_long_outlined,
      BookingAction.bookAgain => Icons.refresh_rounded,
      BookingAction.contactProfessional => Icons.phone_outlined,
      BookingAction.contactSupport => Icons.support_agent_outlined,
    };
  }

  Color? _iconColor(BookingAction action) {
    if (action == BookingAction.cancelBooking) {
      return Colors.red;
    }
    return null;
  }

  Future<void> _handleAction(BuildContext context, WidgetRef ref, BookingAction action) async {
    switch (action) {
      case BookingAction.liveStatus:
        await BookingTrackingModal.show(
          context,
          booking: booking,
          liveMode: true,
        );
      case BookingAction.reschedule:
        await RescheduleBookingModal.show(context, booking);
      case BookingAction.cancelBooking:
        await _confirmCancel(context, ref);
      case BookingAction.rateReview:
        await ReviewModal.show(context, booking);
      case BookingAction.viewInvoice:
        await BookingDetailsModal.show(
          context,
          booking: booking,
          title: 'Invoice',
          showInvoice: true,
        );
      case BookingAction.viewDetails:
        await BookingDetailsModal.show(context, booking: booking);
      case BookingAction.bookAgain:
        await BookAgainModal.show(context, booking);
      case BookingAction.contactProfessional:
        await _showContactDialog(
          context,
          title: 'Contact Professional',
          name: 'Rajesh Kumar',
          phone: '+91 98765 43210',
        );
      case BookingAction.contactSupport:
        await _showContactDialog(
          context,
          title: 'Contact Support',
          name: 'Home Services Support',
          phone: '+91 1800 123 456',
        );
    }
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Booking'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    ref.read(mockBookingsProvider.notifier).cancelBooking(booking.id);

    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Cancelled'),
        content: const Text('Booking cancelled successfully.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showContactDialog(
    BuildContext context, {
    required String title,
    required String name,
    required String phone,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SelectableText(phone),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openMenu(BuildContext context, WidgetRef ref) {
    final actions = _actionsForStatus();
    if (_isMobile(context)) {
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.semantic.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    booking.serviceName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.semantic.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...actions.map(
                (action) => ListTile(
                  leading: Icon(
                    _icon(action),
                    color: _iconColor(action),
                  ),
                  title: Text(
                    _label(action),
                    style: TextStyle(
                      color: _iconColor(action),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _handleAction(context, ref, action);
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Booking Actions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: context.semantic.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              ...actions.map(
                (action) => ListTile(
                  leading: Icon(
                    _icon(action),
                    color: _iconColor(action),
                  ),
                  title: Text(
                    _label(action),
                    style: TextStyle(color: _iconColor(action)),
                  ),
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    _handleAction(context, ref, action);
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      onPressed: () => _openMenu(context, ref),
      icon: const Icon(Icons.more_vert),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      visualDensity: VisualDensity.compact,
      tooltip: 'Booking actions',
    );
  }
}
