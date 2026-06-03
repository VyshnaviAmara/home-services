import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_providers.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';

class EditProfileState {
  const EditProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.profile,
  });

  final bool isLoading;
  final bool isSaving;
  final String? error;
  final UserProfileEntity? profile;

  EditProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    UserProfileEntity? profile,
    bool clearError = false,
  }) {
    return EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      profile: profile ?? this.profile,
    );
  }
}

class EditProfileViewModel extends Notifier<EditProfileState> {
  @override
  EditProfileState build() {
    _load();
    return const EditProfileState(isLoading: true);
  }

  Future<void> _load() async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) {
      state = const EditProfileState(isLoading: false);
      return;
    }
    try {
      final profile = await ref.read(profileRepositoryProvider).getProfile(user.uid);
      state = EditProfileState(isLoading: false, profile: profile);
    } catch (_) {
      state = const EditProfileState(
        isLoading: false,
        error: 'Could not load profile',
      );
    }
  }

  Future<bool> save({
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
      state = state.copyWith(isSaving: false, profile: profile);
      return true;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to save. Please try again.',
      );
      return false;
    }
  }
}

final editProfileViewModelProvider =
    NotifierProvider<EditProfileViewModel, EditProfileState>(EditProfileViewModel.new);
