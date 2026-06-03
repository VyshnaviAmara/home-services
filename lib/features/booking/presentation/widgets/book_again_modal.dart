import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/semantic_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../services/data/datasources/services_catalog.dart';
import '../../../services/domain/entities/service_entity.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/mock_bookings_provider.dart';

/// Centered modal for re-booking a service without leaving My Bookings.
class BookAgainModal extends ConsumerWidget {
  const BookAgainModal({super.key, required this.booking});

  final BookingEntity booking;

  static double modalWidthFor(double screenWidth) {
    if (screenWidth >= 1024) return 550;
    if (screenWidth >= 600) return screenWidth * 0.70;
    return screenWidth * 0.90;
  }

  static Future<void> show(BuildContext context, BookingEntity booking) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BookAgainModal(booking: booking);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  ServiceEntity? _findService() {
    for (final service in ServicesCatalog.all) {
      if (service.id == booking.serviceId) return service;
    }
    return null;
  }

  String _durationLabel(ServiceEntity? service) {
    if (service != null) return service.durationLabel;
    return booking.timeSlot;
  }

  void _confirm(BuildContext context, WidgetRef ref) {
    ref.read(mockBookingsProvider.notifier).bookAgain(booking);
    Navigator.of(context).pop();

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
        title: const Text('Success'),
        content: const Text('Service booked successfully.'),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final semantic = context.semantic;
    final service = _findService();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final modalWidth = modalWidthFor(screenWidth);
    final imageUrl = service?.imageUrl;
    final description = service?.description ?? booking.serviceName;
    final price = service?.price ?? booking.estimatedPrice;
    final duration = _durationLabel(service);
    final addressLine =
        '${booking.address}, ${booking.city} – ${booking.pincode}';

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
          Center(
            child: GestureDetector(
              onTap: () {},
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: modalWidth),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: semantic.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 32,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Book Again',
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
                              tooltip: 'Close',
                            ),
                          ],
                        ),
                        if (imageUrl != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Container(
                                height: 160,
                                color: semantic.primaryLight,
                                child: const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                              errorWidget: (_, _, _) => Container(
                                height: 160,
                                color: semantic.primaryLight,
                                child: const Icon(
                                  Icons.home_repair_service_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Text(
                          booking.serviceName,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: semantic.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: semantic.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(
                          icon: Icons.payments_outlined,
                          label: 'Price',
                          value: Formatters.currency(price),
                          valueColor: AppColors.primary,
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          icon: Icons.schedule_outlined,
                          label: 'Duration',
                          value: duration,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Selected Address',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: semantic.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: semantic.primaryLight.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: semantic.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  addressLine,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: semantic.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                                onPressed: () => _confirm(context, ref),
                                child: const Text('Confirm Booking'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Row(
      children: [
        Icon(icon, size: 18, color: semantic.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            color: semantic.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? semantic.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
