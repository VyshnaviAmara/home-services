import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_modal_overlay.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/saved_address_entity.dart';
import '../providers/address_form_modal_provider.dart';
import '../providers/mock_saved_addresses_provider.dart';
import '../providers/saved_addresses_modal_provider.dart';
import 'address_card.dart';
import 'address_form_modal.dart';
import 'empty_addresses_view.dart';

import '../../../../core/theme/semantic_colors.dart';
class SavedAddressesModalOverlay extends ConsumerWidget {
  const SavedAddressesModalOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(savedAddressesModalOpenProvider);

    return AnimatedModalOverlay(
      isOpen: isOpen,
      onClose: () => ref.read(savedAddressesModalOpenProvider.notifier).close(),
      child: const SavedAddressesModal(),
    );
  }
}

class SavedAddressesModal extends ConsumerWidget {
  const SavedAddressesModal({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavedAddressEntity address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text(
          'Remove ${address.label} address from ${address.city}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(mockSavedAddressesProvider.notifier).delete(address.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(mockSavedAddressesProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = AnimatedModalShell.maxWidthFor(screenWidth);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.55;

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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      'Saved Addresses',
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
                      ref.read(savedAddressesModalOpenProvider.notifier).close(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: PrimaryButton(
              label: '+ Add Address',
              onPressed: () => ref.read(addressFormModalProvider.notifier).openAdd(),
            ),
          ),
          if (addresses.isEmpty)
            EmptyAddressesView(
              onAddTap: () => ref.read(addressFormModalProvider.notifier).openAdd(),
            )
          else
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxListHeight),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: addresses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    return AddressCard(
                      address: address,
                      onEdit: () =>
                          ref.read(addressFormModalProvider.notifier).openEdit(address),
                      onDelete: () => _confirmDelete(context, ref, address),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AddressFormModalOverlay extends ConsumerWidget {
  const AddressFormModalOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(addressFormModalProvider);

    return AnimatedModalOverlay(
      isOpen: formState.isOpen,
      onClose: () => ref.read(addressFormModalProvider.notifier).close(),
      child: AddressFormModal(editing: formState.editing),
    );
  }
}
