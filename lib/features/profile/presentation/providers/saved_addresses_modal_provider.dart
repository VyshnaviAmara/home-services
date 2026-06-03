import 'package:flutter_riverpod/flutter_riverpod.dart';

class SavedAddressesModalNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;

  void close() => state = false;
}

final savedAddressesModalOpenProvider =
    NotifierProvider<SavedAddressesModalNotifier, bool>(
  SavedAddressesModalNotifier.new,
);
