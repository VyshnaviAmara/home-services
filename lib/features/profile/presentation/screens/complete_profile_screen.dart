import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';
import '../viewmodels/complete_profile_viewmodel.dart';

import '../../../../core/theme/semantic_colors.dart';
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _landmarkController = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _prefillIfNeeded(CompleteProfileState state) {
    if (_prefilled || state.existing == null) return;
    final p = state.existing!;
    _nameController.text = p.fullName;
    _addressController.text = p.address;
    _cityController.text = p.city;
    _pincodeController.text = p.pincode;
    _landmarkController.text = p.landmark ?? '';
    _prefilled = true;
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(completeProfileViewModelProvider.notifier).saveProfile(
          fullName: _nameController.text,
          address: _addressController.text,
          city: _cityController.text,
          pincode: _pincodeController.text,
          landmark: _landmarkController.text,
        );

    if (!success || !mounted) return;

    final profile = ref.read(completeProfileViewModelProvider).existing;
    if (profile != null) {
      ref.read(bookingFlowProvider.notifier).setProfile(profile);
    }

    if (widget.serviceId != null) {
      await ref.read(bookingFlowProvider.notifier).startBooking(widget.serviceId!);
      if (profile != null) {
        ref.read(bookingFlowProvider.notifier).setProfile(profile);
      }
    }

    if (mounted) {
      context.pushReplacement(RoutePaths.bookingSchedule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(completeProfileViewModelProvider);
    _prefillIfNeeded(state);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Profile'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'We need your details to schedule the service at your address.',
                      style: TextStyle(color: context.semantic.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => Validators.requiredField(v, 'Full name'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Address',
                        prefixIcon: Icon(Icons.home_outlined),
                      ),
                      validator: (v) => Validators.requiredField(v, 'Address'),
                      maxLines: 2,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (v) => Validators.requiredField(v, 'City'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Pincode',
                        prefixIcon: Icon(Icons.pin_drop_outlined),
                      ),
                      validator: Validators.pincode,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _landmarkController,
                      decoration: const InputDecoration(
                        labelText: 'Landmark (Optional)',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      textInputAction: TextInputAction.done,
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: 16),
                      Text(state.error!, style: TextStyle(color: AppColors.error)),
                    ],
                    const SizedBox(height: 32),
                    PrimaryButton(
                      label: 'Save & Continue',
                      isLoading: state.isSaving,
                      onPressed: _saveAndContinue,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
