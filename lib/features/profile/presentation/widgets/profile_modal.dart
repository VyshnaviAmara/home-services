import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/firebase_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/profile_modal_provider.dart';
import '../providers/saved_addresses_modal_provider.dart';
import '../providers/settings_modal_provider.dart';
import '../providers/profile_providers.dart';

import '../../../../core/theme/semantic_colors.dart';
/// Full-screen overlay with blur; hosts [ProfileModal].
class ProfileModalOverlay extends ConsumerWidget {
  const ProfileModalOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(profileModalOpenProvider);
    if (!isOpen) return const SizedBox.shrink();

    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => ref.read(profileModalOpenProvider.notifier).close(),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
          const Center(
            child: ProfileModal(),
          ),
        ],
      ),
    );
  }
}

class ProfileModal extends ConsumerStatefulWidget {
  const ProfileModal({super.key});

  @override
  ConsumerState<ProfileModal> createState() => _ProfileModalState();
}

class _ProfileModalState extends ConsumerState<ProfileModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => ref.read(profileModalOpenProvider.notifier).close();

  void _openBookings() {
    _close();
    context.go(RoutePaths.bookings);
  }

  void _openSavedAddresses() {
    ref.read(savedAddressesModalOpenProvider.notifier).open();
  }

  void _openSettings() {
    ref.read(settingsModalOpenProvider.notifier).open();
  }

  double _maxWidth(double screenWidth) {
    if (screenWidth >= 1024) return 400;
    if (screenWidth >= 600) return 380;
    return screenWidth * 0.92;
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final user = ref.watch(authStateProvider).value;
    final phone = user?.phoneNumber ?? 'Not signed in';

    final displayName = profileAsync.maybeWhen(
      data: (p) => p?.fullName.isNotEmpty == true ? p!.fullName : null,
      orElse: () => null,
    );
    final initial = displayName != null && displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';

    final screenWidth = MediaQuery.sizeOf(context).width;

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTap: () {},
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _maxWidth(screenWidth)),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: context.semantic.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 32,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        onPressed: _close,
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: context.semantic.primaryLight,
                        child: Text(
                          initial,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    if (displayName != null) ...[
                      Text(
                        displayName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 4),
                    ],
                    Text(
                      phone,
                      style: TextStyle(color: context.semantic.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    _ModalMenuItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'My Bookings',
                      onTap: _openBookings,
                    ),
                    _ModalMenuItem(
                      icon: Icons.location_on_outlined,
                      label: 'Saved Addresses',
                      onTap: _openSavedAddresses,
                    ),
                    _ModalMenuItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: _openSettings,
                    ),
                    const SizedBox(height: 8),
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

class _ModalMenuItem extends StatelessWidget {
  const _ModalMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: context.semantic.textPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: context.semantic.textSecondary),
          ],
        ),
      ),
    );
  }
}
