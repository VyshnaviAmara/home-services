import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

import '../theme/semantic_colors.dart';
/// Urban Company–style compact search field with responsive width constraints.
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search for services...',
    this.onClear,
    this.showClear = false,
    this.inline = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onClear;
  final bool showClear;
  /// When true, fills parent width (for use inside a [Row] with [Expanded]).
  final bool inline;

  static const double _borderRadius = 14;

  /// Fraction of parent max width used per breakpoint.
  static double widthFactorFor(double maxWidth) {
    if (maxWidth >= 1024) {
      return 0.50; // Web / desktop — compact centered (~50%)
    }
    if (maxWidth >= 600) {
      return 0.55; // Tablet — medium (~55%)
    }
    return 0.88; // Mobile — most of width (~88%)
  }

  static double maxWidthFor(double parentMaxWidth) {
    final factor = widthFactorFor(parentMaxWidth);
    final computed = parentMaxWidth * factor;
    // Keep web/tablet within ~40–60% band; cap very wide desktops.
    if (parentMaxWidth >= 1024) {
      return computed.clamp(320.0, 560.0);
    }
    if (parentMaxWidth >= 600) {
      return computed.clamp(280.0, 480.0);
    }
    return computed;
  }

  @override
  Widget build(BuildContext context) {
    if (inline) {
      return _SearchBarField(
        controller: controller,
        onChanged: onChanged,
        hintText: hintText,
        onClear: onClear,
        showClear: showClear,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = maxWidthFor(constraints.maxWidth);

        return Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: barWidth,
            child: _SearchBarField(
              controller: controller,
              onChanged: onChanged,
              hintText: hintText,
              onClear: onClear,
              showClear: showClear,
            ),
          ),
        );
      },
    );
  }
}

class _SearchBarField extends StatelessWidget {
  const _SearchBarField({
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.onClear,
    required this.showClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      color: context.semantic.surface,
      borderRadius: BorderRadius.circular(SearchBarWidget._borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SearchBarWidget._borderRadius),
          border: Border.all(color: context.semantic.border),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: context.semantic.textSecondary,
              fontSize: 15,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: context.semantic.textSecondary,
              size: 22,
            ),
            suffixIcon: showClear
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: context.semantic.textSecondary,
                    onPressed: onClear,
                    tooltip: 'Clear search',
                  )
                : null,
            filled: true,
            fillColor: context.semantic.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(SearchBarWidget._borderRadius),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(SearchBarWidget._borderRadius),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(SearchBarWidget._borderRadius),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
