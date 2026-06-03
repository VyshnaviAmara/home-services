import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/saved_address_entity.dart';

import '../../../../core/theme/semantic_colors.dart';
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedAddressEntity address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  IconData _typeIcon(String label) {
    return switch (label.toLowerCase()) {
      'home' => Icons.home_outlined,
      'office' => Icons.business_outlined,
      _ => Icons.location_on_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.semantic.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.semantic.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.semantic.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_typeIcon(address.label), size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                address.label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: context.semantic.textPrimary,
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            address.streetLine,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: context.semantic.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            address.city,
            style: TextStyle(fontSize: 13, color: context.semantic.textSecondary),
          ),
          SizedBox(height: 4),
          Text(
            address.pincode,
            style: TextStyle(fontSize: 13, color: context.semantic.textSecondary),
          ),
          if (address.landmark != null && address.landmark!.trim().isNotEmpty) ...[
            SizedBox(height: 4),
            Text(
              'Landmark: ${address.landmark}',
              style: TextStyle(fontSize: 12, color: context.semantic.textSecondary),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.6)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
