import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

import '../../../../core/theme/semantic_colors.dart';
class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({
    super.key,
    required this.serviceName,
    required this.dateLabel,
    required this.timeSlot,
    required this.address,
    required this.price,
  });

  final String serviceName;
  final String dateLabel;
  final String timeSlot;
  final String address;
  final double price;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.semantic.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.semantic.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            serviceName,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: context.semantic.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _SummaryRow(icon: Icons.calendar_today_outlined, label: dateLabel),
          const SizedBox(height: 10),
          _SummaryRow(icon: Icons.schedule_outlined, label: timeSlot),
          const SizedBox(height: 10),
          _SummaryRow(icon: Icons.location_on_outlined, label: address),
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Estimated price',
                style: TextStyle(color: context.semantic.textSecondary),
              ),
              Text(
                Formatters.currency(price),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: context.semantic.textPrimary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
