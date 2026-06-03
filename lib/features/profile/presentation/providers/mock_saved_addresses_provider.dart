import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/addresses_mock_data.dart';
import '../../domain/entities/saved_address_entity.dart';

class MockSavedAddressesNotifier extends Notifier<List<SavedAddressEntity>> {
  @override
  List<SavedAddressEntity> build() => List.of(AddressesMockData.initial);

  void add(SavedAddressEntity address) {
    state = [...state, address];
  }

  void update(SavedAddressEntity address) {
    state = [
      for (final item in state)
        if (item.id == address.id) address else item,
    ];
  }

  void delete(String id) {
    state = state.where((a) => a.id != id).toList();
  }
}

final mockSavedAddressesProvider =
    NotifierProvider<MockSavedAddressesNotifier, List<SavedAddressEntity>>(
  MockSavedAddressesNotifier.new,
);
