import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/widgets/error_view.dart';
import '../providers/services_providers.dart';
import '../widgets/service_list_tile.dart';

import '../../../../core/theme/semantic_colors.dart';
class ServiceListingScreen extends ConsumerWidget {
  const ServiceListingScreen({
    super.key,
    required this.categoryId,
    this.categoryName,
  });

  final String categoryId;
  final String? categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesByCategoryProvider(categoryId));
    final resolvedName =
        categoryName ?? ref.watch(categoryNameProvider(categoryId)) ?? 'Services';

    return Scaffold(
      appBar: AppBar(
        title: Text(resolvedName),
      ),
      body: servicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: 'Could not load services',
          onRetry: () => ref.invalidate(servicesByCategoryProvider(categoryId)),
        ),
        data: (services) {
          if (services.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 48, color: context.semantic.textSecondary),
                    const SizedBox(height: 16),
                    Text(
                      'No services in $resolvedName yet',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final service = services[index];
              return ServiceListTile(
                service: service,
                onTap: () => context.push('${RoutePaths.service}/${service.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
