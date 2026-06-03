import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';

class ProfileFormData {
  ProfileFormData({
    required this.fullName,
    required this.address,
    required this.city,
    required this.pincode,
    this.landmark,
  });

  final String fullName;
  final String address;
  final String city;
  final String pincode;
  final String? landmark;
}

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.onSubmit,
    this.initialFullName = '',
    this.initialAddress = '',
    this.initialCity = '',
    this.initialPincode = '',
    this.initialLandmark = '',
    this.isLoading = false,
  });

  final void Function(ProfileFormData data) onSubmit;
  final String initialFullName;
  final String initialAddress;
  final String initialCity;
  final String initialPincode;
  final String initialLandmark;
  final bool isLoading;

  @override
  State<ProfileForm> createState() => ProfileFormState();
}

class ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _landmarkController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialFullName);
    _addressController = TextEditingController(text: widget.initialAddress);
    _cityController = TextEditingController(text: widget.initialCity);
    _pincodeController = TextEditingController(text: widget.initialPincode);
    _landmarkController = TextEditingController(text: widget.initialLandmark);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      ProfileFormData(
        fullName: _nameController.text,
        address: _addressController.text,
        city: _cityController.text,
        pincode: _pincodeController.text,
        landmark: _landmarkController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
            onFieldSubmitted: (_) => submit(),
          ),
        ],
      ),
    );
  }
}
