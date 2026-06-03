import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/service_preview_entity.dart';

import '../../../../core/theme/semantic_colors.dart';

/// Dimensions for featured horizontal service cards.
class FeaturedServiceCardLayout {
  FeaturedServiceCardLayout._();

  static const double cardWidth = 280;
  static const double cardHeight = 248;
  static const double imageHeightRatio = 0.55;

  static double get imageHeight => cardHeight * imageHeightRatio;
}

class ServicePreviewCard extends StatelessWidget {
  const ServicePreviewCard({
    super.key,
    required this.service,
    required this.onTap,
    this.compact = false,
  });

  final ServicePreviewEntity service;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _HorizontalCard(service: service, onTap: onTap);
    }
    return _VerticalCard(service: service, onTap: onTap);
  }
}

class _HorizontalCard extends StatelessWidget {
  const _HorizontalCard({required this.service, required this.onTap});

  final ServicePreviewEntity service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return SizedBox(
      width: FeaturedServiceCardLayout.cardWidth,
      height: FeaturedServiceCardLayout.cardHeight,
      child: Material(
        color: semantic.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: semantic.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: FeaturedServiceCardLayout.imageHeight,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: _ServiceImage(
                      url: service.imageUrl,
                      width: FeaturedServiceCardLayout.cardWidth,
                      height: FeaturedServiceCardLayout.imageHeight,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            service.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              height: 1.25,
                              color: semantic.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _RatingRow(
                          rating: service.rating,
                          reviewCount: service.reviewCount,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              Formatters.currency(service.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                                fontSize: 16,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '•',
                                style: TextStyle(
                                  color: semantic.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                service.durationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: semantic.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
class _VerticalCard extends StatelessWidget {
  const _VerticalCard({required this.service, required this.onTap});

  final ServicePreviewEntity service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.semantic.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            _ServiceImage(url: service.imageUrl, width: 100, height: 100),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.semantic.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _RatingRow(rating: service.rating, reviewCount: service.reviewCount),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          Formatters.currency(service.price),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '• ${service.durationLabel}',
                          style: TextStyle(
                            color: context.semantic.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.chevron_right, color: context.semantic.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceImage extends StatelessWidget {
  const _ServiceImage({
    required this.url,
    this.width,
    this.height = 100,
  });

  final String url;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (_, _) => Container(
        width: width,
        height: height,
        color: context.semantic.primaryLight,
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (_, _, _) => Container(
        width: width,
        height: height,
        color: context.semantic.primaryLight,
        child: const Icon(Icons.image_not_supported_outlined),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.reviewCount});

  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB800)),
        const SizedBox(width: 4),
        Text(
          '${Formatters.rating(rating)} ($reviewCount reviews)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: context.semantic.textSecondary,
          ),
        ),
      ],
    );
  }
}
