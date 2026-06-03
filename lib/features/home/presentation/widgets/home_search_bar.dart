import 'package:flutter/material.dart';

import '../../../../core/widgets/search_bar_widget.dart';

/// Home feature wrapper around the shared [SearchBarWidget].
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.showClear = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return SearchBarWidget(
      controller: controller,
      onChanged: onChanged,
      onClear: onClear,
      showClear: showClear,
    );
  }
}
