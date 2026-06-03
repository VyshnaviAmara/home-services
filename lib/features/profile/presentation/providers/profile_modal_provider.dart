import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileModalNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;

  void close() => state = false;

  void toggle() => state = !state;
}

final profileModalOpenProvider =
    NotifierProvider<ProfileModalNotifier, bool>(ProfileModalNotifier.new);
