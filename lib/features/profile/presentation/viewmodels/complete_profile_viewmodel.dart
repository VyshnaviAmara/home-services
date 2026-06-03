import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_providers.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';

class CompleteProfileState {
  const CompleteProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.existing,
  });

  final bool isLoading;
  final bool isSaving;
  final String? error;
  final UserProfileEntity? existing;

  CompleteProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    UserProfileEntity? existing,
    bool clearError = false,
  }) {
    return CompleteProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      existing: existing ?? this.existing,
    );
  }
}

class CompleteProfileViewModel extends Notifier<CompleteProfileState> {
  @override
  CompleteProfileState build() {
    _loadExisting();
    return const CompleteProfileState(isLoading: true);
  }

  Future<void> _loadExisting() async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) {
      state = const CompleteProfileState(isLoading: false);
      return;
    }
    try {
      final profile = await ref.read(profileRepositoryProvider).getProfile(user.uid);
      state = CompleteProfileState(isLoading: false, existing: profile);
    } catch (_) {
      state = const CompleteProfileState(
        isLoading: false,
        error: 'Could not load profile',
      );
    }
  }

  Future<bool> saveProfile({
    required String fullName,
    required String address,
    required String city,
    required String pincode,
    String? landmark,
  }) async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return false;

    state = state.copyWith(isSaving: true, clearError: true);

    try {
      final profile = UserProfileEntity(
        fullName: fullName.trim(),
        address: address.trim(),
        city: city.trim(),
        pincode: pincode.trim(),
        landmark: (landmark == null || landmark.trim().isEmpty) ? null : landmark.trim(),
        isComplete: true,
      );

      await ref.read(profileRepositoryProvider).saveProfile(
            userId: user.uid,
            profile: profile,
          );

      ref.invalidate(currentUserProfileProvider);
      state = state.copyWith(isSaving: false, existing: profile);
      return true;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to save profile. Please try again.',
      );
      return false;
    }
  }
}

final completeProfileViewModelProvider =
    NotifierProvider<CompleteProfileViewModel, CompleteProfileState>(
  CompleteProfileViewModel.new,
);
