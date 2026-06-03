import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/category_entity.dart';
import '../utils/category_icons.dart';
import 'section_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/semantic_colors.dart';

/// Responsive width and column rules for the Categories section.
class CategoriesLayout {
  CategoriesLayout._();

  /// Mobile 95%, tablet 85%, desktop 80% capped at 1200px.
  static double containerWidth(double parentMaxWidth) {
    if (!parentMaxWidth.isFinite || parentMaxWidth <= 0) {
      return 1200;
    }
    if (parentMaxWidth >= 1024) {
      return math.min(parentMaxWidth * 0.83, 1200);
    }
    if (parentMaxWidth >= 600) {
      return parentMaxWidth * 0.88;
    }
    return parentMaxWidth * 0.97;
  }

  /// Desktop 3, tablet 2, mobile 1–2 by width.
  static int crossAxisCountFor(double sectionWidth) {
    if (sectionWidth >= 1024) return 3;
    if (sectionWidth >= 600) return 2;
    if (sectionWidth < 380) return 1;
    return 2;
  }

  static const double gridSpacing = 14;

  /// Fixed row height for each category card (used as [SliverGridDelegate.mainAxisExtent]).
  static const double cardHeight = 260;

  /// Cell width ÷ [cardHeight]. Higher ratio = wider/shorter cell; lower = taller cell.
  static double childAspectRatioFor(double sectionWidth, int crossAxisCount) {
    final cellWidth =
        (sectionWidth - gridSpacing * (crossAxisCount - 1)) / crossAxisCount;
    return cellWidth / cardHeight;
  }
}

/// Centered Categories block with header and responsive grid.
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.showHeader = true,
    this.padding = const EdgeInsets.symmetric(vertical: 24),
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity category) onCategoryTap;
  final bool showHeader;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sectionWidth = CategoriesLayout.containerWidth(constraints.maxWidth);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: sectionWidth,
            child: Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showHeader) const SectionHeader(title: 'Categories'),
                  CategoryGrid(
                    categories: categories,
                    onCategoryTap: onCategoryTap,
                    sectionWidth: sectionWidth,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    required this.sectionWidth,
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity category) onCategoryTap;
  final double sectionWidth;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = CategoriesLayout.crossAxisCountFor(sectionWidth);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: CategoriesLayout.gridSpacing,
        crossAxisSpacing: CategoriesLayout.gridSpacing,
        mainAxisExtent: CategoriesLayout.cardHeight,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          onTap: () => onCategoryTap(category),
        );
      },
    );
  }
}

class CategoryCard extends StatefulWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  final CategoryEntity category;
  final VoidCallback onTap;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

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
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: semantic.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        CategoryIcons.fromName(widget.category.iconName),
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        height: 1.2,
                        color: semantic.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          widget.category.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            color: semantic.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
