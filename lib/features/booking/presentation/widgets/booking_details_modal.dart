import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/semantic_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/booking_entity.dart';
import 'booking_status_badge.dart';

class BookingDetailsModal extends StatelessWidget {
  const BookingDetailsModal({
    super.key,
    required this.booking,
    this.title = 'Booking Details',
    this.showInvoice = false,
  });

  final BookingEntity booking;
  final String title;
  final bool showInvoice;

  static Future<void> show(
    BuildContext context, {
    required BookingEntity booking,
    String title = 'Booking Details',
    bool showInvoice = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => BookingDetailsModal(
        booking: booking,
        title: title,
        showInvoice: showInvoice,
      ),
    );
  }

  String _formatDate() {
    final parsed = DateTime.tryParse(booking.scheduledDate);
    if (parsed == null) return booking.scheduledDate;
    return DateFormat('EEE, d MMM yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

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
              const SizedBox(height: 8),
              BookingStatusBadge(status: booking.status),
              const SizedBox(height: 20),
              _DetailLine(label: 'Service', value: booking.serviceName),
              _DetailLine(label: 'Date', value: _formatDate()),
              _DetailLine(label: 'Time', value: booking.timeSlot),
              _DetailLine(
                label: 'Address',
                value: '${booking.address}, ${booking.city} – ${booking.pincode}',
              ),
              _DetailLine(
                label: showInvoice ? 'Amount Paid' : 'Estimated Price',
                value: Formatters.currency(booking.estimatedPrice),
              ),
              if (showInvoice) ...[
                const SizedBox(height: 12),
                _DetailLine(
                  label: 'Invoice ID',
                  value: 'INV-${booking.id.toUpperCase()}',
                ),
                _DetailLine(
                  label: 'Payment',
                  value: 'Paid via UPI',
                ),
              ],
              if (booking.userRating != null) ...[
                const SizedBox(height: 12),
                _DetailLine(
                  label: 'Your Rating',
                  value: '${booking.userRating} / 5 stars',
                ),
                if (booking.userReview != null && booking.userReview!.isNotEmpty)
                  _DetailLine(label: 'Your Review', value: booking.userReview!),
              ],
              const SizedBox(height: 20),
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

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: semantic.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: semantic.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
