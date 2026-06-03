import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../home/presentation/viewmodels/home_viewmodel.dart';
import '../../../profile/presentation/providers/address_form_modal_provider.dart';
import '../../../profile/presentation/providers/profile_modal_provider.dart';
import '../../../profile/presentation/providers/saved_addresses_modal_provider.dart';
import '../../../profile/presentation/providers/settings_modal_provider.dart';
import '../../../profile/presentation/widgets/profile_modal.dart';
import '../../../profile/presentation/widgets/saved_addresses_modal.dart';
import '../../../profile/presentation/widgets/settings_modal.dart';
import '../widgets/app_header.dart';

/// App shell with global header (logo · search · profile). No bottom navigation.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location != RoutePaths.home) {
      context.go(RoutePaths.home);
    }
    ref.read(homeViewModelProvider.notifier).onSearchChanged(query);
  }

  void _onSearchClear() {
    _searchController.clear();
    ref.read(homeViewModelProvider.notifier).clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeViewModelProvider, (previous, next) {
      final query = next.value?.searchQuery ?? '';
      if (_searchController.text != query) {
        _searchController.text = query;
      }
    });

    final profileModalOpen = ref.watch(profileModalOpenProvider);
    final savedAddressesOpen = ref.watch(savedAddressesModalOpenProvider);
    final addressFormOpen = ref.watch(
      addressFormModalProvider.select((state) => state.isOpen),
    );
    final settingsOpen = ref.watch(settingsModalOpenProvider);
    final anyModalOpen = profileModalOpen ||
        savedAddressesOpen ||
        addressFormOpen ||
        settingsOpen;
    final homeState = ref.watch(homeViewModelProvider).value;
    final hasActiveSearch = homeState?.hasActiveSearch ?? false;

    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                bottom: false,
                child: AppHeader(
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  onSearchClear: _onSearchClear,
                  showClear: hasActiveSearch,
                  onProfileTap: () =>
                      ref.read(profileModalOpenProvider.notifier).open(),
                ),
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: AbsorbPointer(
                    absorbing: anyModalOpen,
                    child: widget.child,
                  ),
                ),
              ),
            ],
          ),
        ),
        const ProfileModalOverlay(),
        const SavedAddressesModalOverlay(),
        const AddressFormModalOverlay(),
        const SettingsModalOverlay(),
      ],
    );
  }
}
