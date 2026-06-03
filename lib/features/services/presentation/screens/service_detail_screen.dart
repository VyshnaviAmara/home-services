import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../booking/presentation/utils/booking_navigation.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/services_providers.dart';
import '../widgets/benefits_list.dart';
import '../widgets/reviews_section.dart';

import '../../../../core/theme/semantic_colors.dart';
class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceDetailProvider(serviceId));

    return serviceAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: 'Service not found',
          onRetry: () => ref.invalidate(serviceDetailProvider(serviceId)),
        ),
      ),
      data: (service) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: CachedNetworkImage(
                  imageUrl: service.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(color: context.semantic.primaryLight),
                  errorWidget: (_, _, _) => Container(
                    color: context.semantic.primaryLight,
                    child: const Icon(Icons.image_not_supported_outlined, size: 48),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 20),
                        SizedBox(width: 4),
                        Text(
                          '${Formatters.rating(service.rating)} • ${service.reviewCount} reviews',
                          style: TextStyle(color: context.semantic.textSecondary),
                        ),
                        Spacer(),
                        Text(
                          service.durationLabel,
                          style: TextStyle(color: context.semantic.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      service.description,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.semantic.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _PricingCard(price: service.price),
                    const SizedBox(height: 28),
                    Text(
                      'What\'s included',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    BenefitsList(benefits: service.benefits),
                    const SizedBox(height: 28),
                    Text(
                      'Reviews & ratings',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ReviewsSection(
                      reviews: service.reviews,
                      averageRating: service.rating,
                      reviewCount: service.reviewCount,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Starts at',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.semantic.textSecondary,
                      ),
                    ),
                    Text(
                      Formatters.currency(service.price),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    label: 'Book Now',
                    onPressed: () => startBookNowFlow(context, ref, service.id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.semantic.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated price',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.semantic.textSecondary,
                  ),
                ),
                Text(
                  Formatters.currency(price),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Taxes extra',
            style: TextStyle(fontSize: 12, color: context.semantic.textSecondary),
          ),
        ],
      ),
    );
  }
}
