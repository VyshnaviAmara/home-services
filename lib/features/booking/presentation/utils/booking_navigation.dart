import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/firebase_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../providers/booking_flow_provider.dart';

Future<void> startBookNowFlow(
  BuildContext context,
  WidgetRef ref,
  String serviceId,
) async {
  await ref.read(bookingFlowProvider.notifier).startBooking(serviceId);

  if (!context.mounted) return;

  final flow = ref.read(bookingFlowProvider);
  if (flow.error != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(flow.error!)));
    return;
  }

  final user = ref.read(firebaseAuthProvider).currentUser;
  if (user == null) return;

  final isComplete = await ref.read(profileRepositoryProvider).isProfileComplete(user.uid);
  if (!context.mounted) return;

  if (!isComplete) {
    context.push(RoutePaths.profileComplete, extra: serviceId);
    return;
  }

  final profile = ref.read(bookingFlowProvider).profile ??
      await ref.read(profileRepositoryProvider).getProfile(user.uid);
  if (!context.mounted) return;

  if (profile != null) {
    ref.read(bookingFlowProvider.notifier).setProfile(profile);
  }
  context.push(RoutePaths.bookingSchedule);
}
