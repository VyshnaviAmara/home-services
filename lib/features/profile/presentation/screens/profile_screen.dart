import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/firebase_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';
import '../utils/profile_mappers.dart';
import '../widgets/profile_menu_tile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to book services.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final repo = await ref.read(authRepositoryFutureProvider.future);
    await repo.signOut();
    if (context.mounted) {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final user = ref.watch(authStateProvider).value;
    final phone = user?.phoneNumber ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(currentUserProfileProvider),
            child: const Text('Retry'),
          ),
        ),
        data: (profile) {
          final displayName = profile?.fullName.isNotEmpty == true
              ? profile!.fullName
              : 'Home Services User';
          final address = ProfileMappers.toPrimaryAddress(profile);

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(currentUserProfileProvider),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _ProfileHeader(
                  name: displayName,
                  phone: phone,
                  isComplete: profile?.isComplete ?? false,
                ),
                const SizedBox(height: 28),
                ProfileMenuTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  subtitle: profile?.isComplete == true ? 'Update your personal details' : 'Add your details',
                  onTap: () => context.push(RoutePaths.profileEdit),
                ),
                const SizedBox(height: 12),
                ProfileMenuTile(
                  icon: Icons.location_on_outlined,
                  title: 'Manage Addresses',
                  subtitle: address != null ? address.fullAddress : 'Add a service address',
                  onTap: () => context.push(RoutePaths.profileAddresses),
                ),
                const SizedBox(height: 12),
                ProfileMenuTile(
                  icon: Icons.history,
                  title: 'Booking History',
                  subtitle: 'View all your past and upcoming bookings',
                  onTap: () => context.go(RoutePaths.bookings),
                ),
                const SizedBox(height: 28),
                ProfileMenuTile(
                  icon: Icons.logout,
                  title: 'Log out',
                  iconColor: AppColors.error,
                  titleColor: AppColors.error,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.phone,
    required this.isComplete,
  });

  final String name;
  final String phone;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    phone,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isComplete ? 'Profile complete' : 'Profile incomplete',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
