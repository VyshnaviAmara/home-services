import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/phone_login_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/booking/presentation/screens/booking_confirmation_screen.dart';
import '../../features/booking/presentation/screens/my_bookings_screen.dart';
import '../../features/booking/presentation/screens/schedule_service_screen.dart';
import '../../features/profile/presentation/screens/complete_profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/manage_addresses_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/services/presentation/screens/service_detail_screen.dart';
import '../../features/services/presentation/screens/service_listing_screen.dart';
import '../../features/shell/presentation/screens/main_shell_screen.dart';
import '../constants/route_paths.dart';
import '../services/firebase_providers.dart';

final _routerRefreshProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier();
  ref.listen(authStateProvider, (_, _) => notifier.refresh());
  ref.listen(sessionServiceProvider, (_, _) => notifier.refresh());
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final refresh = ref.watch(_routerRefreshProvider);

  return GoRouter(
    initialLocation: RoutePaths.login,
    refreshListenable: refresh,
    redirect: (context, state) {
      final isLoggedIn = authState.maybeWhen(
        data: (user) => user != null,
        orElse: () => false,
      );
      final isAuthRoute = state.matchedLocation == RoutePaths.login ||
          state.matchedLocation == RoutePaths.otp;

      if (!isLoggedIn && !isAuthRoute) {
        return RoutePaths.login;
      }
      if (isLoggedIn && isAuthRoute) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const PhoneLoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpVerificationScreen(phoneNumber: phone);
        },
      ),
      ShellRoute(
        builder: (context, state, child) => MainShellScreen(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: RoutePaths.bookings,
            builder: (context, state) => const MyBookingsScreen(),
          ),
          GoRoute(
            path: RoutePaths.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '${RoutePaths.category}/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final name = state.extra as String?;
          return ServiceListingScreen(categoryId: id, categoryName: name);
        },
      ),
      GoRoute(
        path: '${RoutePaths.service}/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ServiceDetailScreen(serviceId: id);
        },
      ),
      GoRoute(
        path: RoutePaths.profileComplete,
        builder: (context, state) {
          final serviceId = state.extra as String?;
          return CompleteProfileScreen(serviceId: serviceId);
        },
      ),
      GoRoute(
        path: RoutePaths.bookingSchedule,
        builder: (context, state) => const ScheduleServiceScreen(),
      ),
      GoRoute(
        path: RoutePaths.bookingConfirm,
        builder: (context, state) => const BookingConfirmationScreen(),
      ),
      GoRoute(
        path: RoutePaths.profileEdit,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.profileAddresses,
        builder: (context, state) => const ManageAddressesScreen(),
      ),
    ],
  );
});

class RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

