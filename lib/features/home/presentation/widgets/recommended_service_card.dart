import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/service_preview_entity.dart';
import '../../../../core/theme/semantic_colors.dart';

/// Standalone layout rules for the Recommended section (independent of Categories).
class RecommendedLayout {
  RecommendedLayout._();

  /// Matches Categories section width visually; not coupled to [CategoriesLayout].
  static double containerWidth(double parentMaxWidth) {
    if (!parentMaxWidth.isFinite || parentMaxWidth <= 0) {
      return 1200;
    }
    if (parentMaxWidth >= 1024) {
      return math.min(parentMaxWidth * 0.80, 1200);
    }
    if (parentMaxWidth >= 600) {
      return parentMaxWidth * 0.85;
    }
    return parentMaxWidth * 0.95;
  }

  /// Compact cards — smaller than Categories (260) and Featured (248).
  static const double cardHeight = 228;

  static const double gridSpacing = 14;
  static const double imageHeightRatio = 0.52;

  /// Desktop 4, tablet 3, mobile 2.
  static int crossAxisCountFor(double sectionWidth) {
    if (sectionWidth >= 1024) return 4;
    if (sectionWidth >= 600) return 3;
    return 2;
  }
}
class RecommendedServiceCard extends StatefulWidget {
  const RecommendedServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  final ServicePreviewEntity service;
  final VoidCallback onTap;

  @override
  State<RecommendedServiceCard> createState() => _RecommendedServiceCardState();
}

class _RecommendedServiceCardState extends State<RecommendedServiceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final imageHeight = RecommendedLayout.cardHeight * RecommendedLayout.imageHeightRatio;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Transform.translate(
        offset: _hovered ? const Offset(0, -2) : Offset.zero,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: semantic.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : semantic.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.10 : 0.05),
                blurRadius: _hovered ? 14 : 8,
                offset: Offset(0, _hovered ? 6 : 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: imageHeight,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: widget.service.imageUrl,
                        width: double.infinity,
                        height: imageHeight,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          color: semantic.primaryLight,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: semantic.primaryLight,
                          child: const Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.service.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              height: 1.2,
                              color: semantic.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Text(
                              widget.service.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.25,
                                color: semantic.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Color(0xFFFFB800),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${Formatters.rating(widget.service.rating)} (${widget.service.reviewCount} reviews)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: semantic.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                Formatters.currency(widget.service.price),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  '•',
                                  style: TextStyle(
                                    color: semantic.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  widget.service.durationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: semantic.textSecondary,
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
      ),
    );
  }
}
