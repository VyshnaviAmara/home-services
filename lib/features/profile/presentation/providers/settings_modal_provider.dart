import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsModalNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;

  void close() => state = false;
}

final settingsModalOpenProvider =
    NotifierProvider<SettingsModalNotifier, bool>(SettingsModalNotifier.new);
