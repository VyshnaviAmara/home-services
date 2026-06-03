import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_providers.dart';
import '../viewmodels/login_viewmodel.dart';
import '../viewmodels/otp_viewmodel.dart';
import 'auth_modal.dart';

/// Shows the app shell underneath; overlays a blurred auth modal when signed out.
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      final wasLoggedIn = previous?.value != null;
      final isLoggedIn = next.value != null;
      if (wasLoggedIn && !isLoggedIn) {
        ref.invalidate(loginViewModelProvider);
        ref.invalidate(otpViewModelProvider);
      }
    });

    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => widget.child,
      error: (_, _) => _AuthOverlay(child: widget.child),
      data: (user) {
        if (user != null) return widget.child;
        return _AuthOverlay(child: widget.child);
      },
    );
  }
}

class _AuthOverlay extends StatelessWidget {
  const _AuthOverlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AbsorbPointer(child: child),
        Positioned.fill(
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.black.withValues(alpha: 0.28),
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: Center(
            child: AuthModal(key: ValueKey('auth-modal')),
          ),
        ),
      ],
    );
  }
}
