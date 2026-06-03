import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/address_form_modal_provider.dart';
import '../providers/profile_modal_provider.dart';
import '../providers/saved_addresses_modal_provider.dart';
import '../providers/settings_modal_provider.dart';

Future<void> confirmAndLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You will need to sign in again to book services.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            'Log out',
            style: TextStyle(color: Theme.of(ctx).colorScheme.error),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  ref.read(profileModalOpenProvider.notifier).close();
  ref.read(settingsModalOpenProvider.notifier).close();
  ref.read(savedAddressesModalOpenProvider.notifier).close();
  ref.read(addressFormModalProvider.notifier).close();

  final repo = await ref.read(authRepositoryFutureProvider.future);
  await repo.signOut();

  if (context.mounted) {
    context.go(RoutePaths.home);
  }
}
