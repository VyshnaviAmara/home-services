import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/saved_address_entity.dart';

class AddressFormModalState {
  const AddressFormModalState({
    this.isOpen = false,
    this.editing,
  });

  final bool isOpen;
  final SavedAddressEntity? editing;

  bool get isEditing => editing != null;

  AddressFormModalState copyWith({
    bool? isOpen,
    SavedAddressEntity? editing,
    bool clearEditing = false,
  }) {
    return AddressFormModalState(
      isOpen: isOpen ?? this.isOpen,
      editing: clearEditing ? null : (editing ?? this.editing),
    );
  }
}

class AddressFormModalNotifier extends Notifier<AddressFormModalState> {
  @override
  AddressFormModalState build() => const AddressFormModalState();

  void openAdd() => state = const AddressFormModalState(isOpen: true);

  void openEdit(SavedAddressEntity address) {
    state = AddressFormModalState(isOpen: true, editing: address);
  }

  void close() => state = const AddressFormModalState(isOpen: false);
}

final addressFormModalProvider =
    NotifierProvider<AddressFormModalNotifier, AddressFormModalState>(
  AddressFormModalNotifier.new,
);
