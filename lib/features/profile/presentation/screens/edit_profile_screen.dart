import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../viewmodels/edit_profile_viewmodel.dart';
import '../widgets/profile_form.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<ProfileFormState>();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editProfileViewModelProvider);

    Future<void> onSave(ProfileFormData data) async {
      final success = await ref.read(editProfileViewModelProvider.notifier).save(
            fullName: data.fullName,
            address: data.address,
            city: data.city,
            pincode: data.pincode,
            landmark: data.landmark,
          );
      if (!context.mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
        context.pop();
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileForm(
                    key: _formKey,
                    initialFullName: state.profile?.fullName ?? '',
                    initialAddress: state.profile?.address ?? '',
                    initialCity: state.profile?.city ?? '',
                    initialPincode: state.profile?.pincode ?? '',
                    initialLandmark: state.profile?.landmark ?? '',
                    onSubmit: onSave,
                  ),
                  if (state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(state.error!, style: const TextStyle(color: AppColors.error)),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Save Changes',
                    isLoading: state.isSaving,
                    onPressed: () => _formKey.currentState?.submit(),
                  ),
                ],
              ),
            ),
    );
  }
}
