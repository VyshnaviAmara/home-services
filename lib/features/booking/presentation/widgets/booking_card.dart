import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../services/data/datasources/services_catalog.dart';
import '../../domain/entities/booking_entity.dart';
import 'booking_actions_menu.dart';
import 'booking_status_badge.dart';

import '../../../../core/theme/semantic_colors.dart';
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});

  final BookingEntity booking;

  String _formatDate() {
    final parsed = DateTime.tryParse(booking.scheduledDate);
    if (parsed == null) return booking.scheduledDate;
    return DateFormat('EEE, d MMM yyyy').format(parsed);
  }

  String? _serviceImageUrl() {
    for (final service in ServicesCatalog.all) {
      if (service.id == booking.serviceId) return service.imageUrl;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _serviceImageUrl();

    return Container(
      decoration: BoxDecoration(
        color: context.semantic.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.semantic.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ServiceThumbnail(imageUrl: imageUrl),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          booking.serviceName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            height: 1.25,
                            color: context.semantic.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BookingStatusBadge(status: booking.status),
                      BookingActionsMenu(booking: booking),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: _formatDate(),
                  ),
                  const SizedBox(height: 6),
                  _DetailRow(
                    icon: Icons.schedule_outlined,
                    label: booking.timeSlot,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    Formatters.currency(booking.estimatedPrice),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: context.semantic.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: context.semantic.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceThumbnail extends StatelessWidget {
  const _ServiceThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: imageUrl != null
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(
                color: context.semantic.primaryLight,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (_, _, _) => Container(
                color: context.semantic.primaryLight,
                child: const Icon(
                  Icons.home_repair_service_outlined,
                  color: AppColors.primary,
                ),
              ),
            )
          : Container(
              color: context.semantic.primaryLight,
              child: const Icon(
                Icons.home_repair_service_outlined,
                color: AppColors.primary,
              ),
            ),
    );
  }
}
