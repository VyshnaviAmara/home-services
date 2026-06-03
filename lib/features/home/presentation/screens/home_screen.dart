import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/service_preview_entity.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/category_grid.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/service_preview_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategory(CategoryEntity category) {
    context.push('${RoutePaths.category}/${category.id}', extra: category.name);
  }

  void _openService(ServicePreviewEntity service) {
    context.push('${RoutePaths.service}/${service.id}');
  }

  @override
  Widget build(BuildContext context) {
    final homeAsync = ref.watch(homeViewModelProvider);

    return Scaffold(
      body: SafeArea(
        child: homeAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(homeViewModelProvider.notifier).refresh(),
          ),
          data: (state) => RefreshIndicator(
            onRefresh: () => ref.read(homeViewModelProvider.notifier).refresh(),
            child: _HomeBody(
              state: state,
              searchController: _searchController,
              onSearchChanged: (q) =>
                  ref.read(homeViewModelProvider.notifier).onSearchChanged(q),
              onSearchClear: () {
                _searchController.clear();
                ref.read(homeViewModelProvider.notifier).clearSearch();
              },
              onCategoryTap: _openCategory,
              onServiceTap: _openService,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.state,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onCategoryTap,
    required this.onServiceTap,
  });

  final HomeUiState state;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final void Function(CategoryEntity) onCategoryTap;
  final void Function(ServicePreviewEntity) onServiceTap;

  @override
  Widget build(BuildContext context) {
    final content = state.content;
    if (content == null) {
      return const SizedBox.shrink();
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What are you looking for?',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Book trusted professionals at home',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                HomeSearchBar(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  onClear: onSearchClear,
                  showClear: state.hasActiveSearch,
                ),
              ],
            ),
          ),
        ),
        if (state.hasActiveSearch)
          SliverToBoxAdapter(child: _SearchResults(state: state, onServiceTap: onServiceTap, onCategoryTap: onCategoryTap))
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: const SectionHeader(title: 'Categories'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: CategoryGrid(
                categories: content.categories,
                onCategoryTap: onCategoryTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: SectionHeader(
                title: 'Featured Services',
                subtitle: 'Top picks this week',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: content.featuredServices.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final service = content.featuredServices[index];
                  return ServicePreviewCard(
                    service: service,
                    compact: true,
                    onTap: () => onServiceTap(service),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: const SectionHeader(
                title: 'Recommended for you',
                subtitle: 'Based on popular bookings',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: content.recommendedServices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final service = content.recommendedServices[index];
                return ServicePreviewCard(
                  service: service,
                  onTap: () => onServiceTap(service),
                );
              },
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.state,
    required this.onServiceTap,
    required this.onCategoryTap,
  });

  final HomeUiState state;
  final void Function(ServicePreviewEntity) onServiceTap;
  final void Function(CategoryEntity) onCategoryTap;

  @override
  Widget build(BuildContext context) {
    if (state.isSearching) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final hasCategories = state.searchCategories.isNotEmpty;
    final hasServices = state.searchServices.isNotEmpty;

    if (!hasCategories && !hasServices) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No results found',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasCategories) ...[
            const SectionHeader(title: 'Categories'),
            CategoryGrid(
              categories: state.searchCategories,
              onCategoryTap: onCategoryTap,
            ),
            const SizedBox(height: 20),
          ],
          if (hasServices) ...[
            const SectionHeader(title: 'Services'),
            ...state.searchServices.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ServicePreviewCard(
                  service: s,
                  onTap: () => onServiceTap(s),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
