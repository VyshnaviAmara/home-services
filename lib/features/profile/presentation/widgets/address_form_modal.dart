import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_modal_overlay.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/saved_address_entity.dart';
import '../providers/address_form_modal_provider.dart';
import '../providers/mock_saved_addresses_provider.dart';

import '../../../../core/theme/semantic_colors.dart';
class AddressFormModal extends ConsumerStatefulWidget {
  const AddressFormModal({super.key, this.editing});

  final SavedAddressEntity? editing;

  @override
  ConsumerState<AddressFormModal> createState() => _AddressFormModalState();
}

class _AddressFormModalState extends ConsumerState<AddressFormModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _houseFlatController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _landmarkController;
  late String _addressType;

  static const _addressTypes = ['Home', 'Office', 'Other'];

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    _addressType = editing?.label ?? 'Home';
    _houseFlatController = TextEditingController(text: editing?.houseFlat ?? '');
    _streetController = TextEditingController(text: editing?.street ?? '');
    _cityController = TextEditingController(text: editing?.city ?? '');
    _stateController = TextEditingController(text: editing?.state ?? '');
    _pincodeController = TextEditingController(text: editing?.pincode ?? '');
    _landmarkController = TextEditingController(text: editing?.landmark ?? '');
  }

  @override
  void dispose() {
    _houseFlatController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final houseFlat = _houseFlatController.text.trim();
    final street = _streetController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final pincode = _pincodeController.text.trim();
    final landmark = _landmarkController.text.trim();

    final combinedAddress = [houseFlat, street].where((p) => p.isNotEmpty).join(', ');

    final entity = SavedAddressEntity(
      id: widget.editing?.id ?? 'addr-${DateTime.now().millisecondsSinceEpoch}',
      label: _addressType,
      houseFlat: houseFlat,
      street: street,
      address: combinedAddress,
      city: city,
      state: state,
      pincode: pincode,
      landmark: landmark.isEmpty ? null : landmark,
      isDefault: widget.editing?.isDefault ?? false,
    );

    final notifier = ref.read(mockSavedAddressesProvider.notifier);
    if (_isEditing) {
      notifier.update(entity);
    } else {
      notifier.add(entity);
    }

    ref.read(addressFormModalProvider.notifier).close();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = AnimatedModalShell.maxWidthFor(screenWidth);
    final maxFormHeight = MediaQuery.sizeOf(context).height * 0.75;

    return AnimatedModalShell(
      maxWidth: maxWidth,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxFormHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        _isEditing ? 'Edit Address' : 'Add Address',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: context.semantic.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        ref.read(addressFormModalProvider.notifier).close(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Address Type',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: context.semantic.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: _addressTypes
                            .map(
                              (type) => ButtonSegment<String>(
                                value: type,
                                label: Text(type),
                              ),
                            )
                            .toList(),
                        selected: {_addressType},
                        onSelectionChanged: (values) {
                          setState(() => _addressType = values.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _houseFlatController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'House / Flat Number',
                          hintText: 'e.g. Flat 402, Block B',
                        ),
                        validator: (v) =>
                            Validators.requiredField(v, 'House / Flat Number'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _streetController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Street / Area',
                          hintText: 'e.g. MG Road, Bandra West',
                        ),
                        validator: (v) =>
                            Validators.requiredField(v, 'Street / Area'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _cityController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'City'),
                        validator: (v) => Validators.requiredField(v, 'City'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _stateController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'State'),
                        validator: (v) => Validators.requiredField(v, 'State'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Pincode'),
                        validator: Validators.pincode,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _landmarkController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Landmark (Optional)',
                          hintText: 'e.g. Near metro station',
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Save',
                        onPressed: _save,
                      ),
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: 'Cancel',
                        onPressed: () =>
                            ref.read(addressFormModalProvider.notifier).close(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
