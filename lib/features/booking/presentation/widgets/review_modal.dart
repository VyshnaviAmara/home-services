import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/semantic_colors.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/mock_bookings_provider.dart';

class ReviewModal extends ConsumerStatefulWidget {
  const ReviewModal({super.key, required this.booking});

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
          child: ReviewModal(booking: booking),
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ReviewModal(booking: booking),
        ),
      ),
    );
  }

  @override
  ConsumerState<ReviewModal> createState() => _ReviewModalState();
}

class _ReviewModalState extends ConsumerState<ReviewModal> {
  late int _rating;
  late final TextEditingController _reviewController;

  @override
  void initState() {
    super.initState();
    _rating = widget.booking.userRating ?? 0;
    _reviewController = TextEditingController(
      text: widget.booking.userReview ?? '',
    );
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating < 1) return;

    ref.read(mockBookingsProvider.notifier).submitReview(
          bookingId: widget.booking.id,
          rating: _rating,
          review: _reviewController.text,
        );

    Navigator.of(context).pop();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
        title: const Text('Thank you!'),
        content: const Text('Your review has been submitted.'),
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
            'Rate & Review',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final star = index + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 36,
                  color: const Color(0xFFFFB800),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Share your experience...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _rating >= 1 ? _submit : null,
            child: const Text('Submit Review'),
          ),
        ],
      ),
    );
  }
}
