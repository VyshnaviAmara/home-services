import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/widgets/animated_modal_overlay.dart';
import '../providers/settings_modal_provider.dart';
import '../utils/logout_action.dart';

import '../../../../core/theme/semantic_colors.dart';
class SettingsModalOverlay extends ConsumerWidget {
  const SettingsModalOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(settingsModalOpenProvider);

    return AnimatedModalOverlay(
      isOpen: isOpen,
      onClose: () => ref.read(settingsModalOpenProvider.notifier).close(),
      child: const SettingsModal(),
    );
  }
}

class SettingsModal extends ConsumerWidget {
  const SettingsModal({super.key});

  static const _themeOptions = <ThemeMode, String>{
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
    ThemeMode.system: 'System Default',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final selectedMode = themeModeAsync.value ?? ThemeMode.light;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = AnimatedModalShell.maxWidthFor(screenWidth);

    return AnimatedModalShell(
      maxWidth: maxWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      ref.read(settingsModalOpenProvider.notifier).close(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle(title: 'Appearance'),
                const SizedBox(height: 8),
                Text(
                  'Theme Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.semantic.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ..._themeOptions.entries.map(
                  (entry) {
                    final isSelected = selectedMode == entry.key;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isSelected ? AppColors.primary : context.semantic.textSecondary,
                      ),
                      title: Text(entry.value),
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(entry.key),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 16),
                const _SectionTitle(title: 'Account'),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.error,
                      size: 22,
                    ),
                  ),
                  title: const Text(
                    'Log out',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                  subtitle: const Text(
                    'Sign out of your account on this device',
                    style: TextStyle(fontSize: 13),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.error),
                  onTap: () => confirmAndLogout(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
