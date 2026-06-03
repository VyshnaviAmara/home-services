import 'package:flutter/material.dart';

import '../../../../core/widgets/app_logo_button.dart';
import '../../../../core/widgets/search_bar_widget.dart';
import '../../../profile/presentation/widgets/profile_avatar_button.dart';

/// Global header: logo (left) · search (center on wide screens) · profile (right).
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.showClear,
    required this.onProfileTap,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final bool showClear;
  final VoidCallback onProfileTap;

  static const double _wideBreakpoint = 600;
  static const double _centeredSearchMaxWidth = 560;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;

        final searchBar = SearchBarWidget(
          controller: searchController,
          onChanged: onSearchChanged,
          onClear: onSearchClear,
          showClear: showClear,
          inline: true,
        );

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppLogoButton(showLabel: true),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _centeredSearchMaxWidth),
                      child: searchBar,
                    ),
                  ),
                ),
                ProfileAvatarButton(onTap: onProfileTap),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const AppLogoButton(),
              const SizedBox(width: 10),
              Expanded(child: searchBar),
              const SizedBox(width: 10),
              ProfileAvatarButton(onTap: onProfileTap),
            ],
          ),
        );
      },
    );
  }
}
