import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/profile_providers.dart';

import '../../../../core/theme/semantic_colors.dart';
class ProfileAvatarButton extends ConsumerWidget {
  const ProfileAvatarButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final user = ref.watch(authStateProvider).value;

    final displayName = profileAsync.maybeWhen(
      data: (p) => p?.fullName.isNotEmpty == true ? p!.fullName : null,
      orElse: () => null,
    );
    final initial = displayName != null && displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';

    return Material(
      color: context.semantic.primaryLight,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: user != null
                ? Text(
                    initial,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                : const Icon(Icons.person_outline, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}
