import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_content_entity.dart';
import '../../domain/entities/service_preview_entity.dart';
import '../providers/home_providers.dart';

class HomeUiState {
  const HomeUiState({
    this.content,
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.searchCategories = const [],
    this.searchServices = const [],
    this.isSearching = false,
  });

  final HomeContentEntity? content;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final List<CategoryEntity> searchCategories;
  final List<ServicePreviewEntity> searchServices;
  final bool isSearching;

  bool get hasActiveSearch => searchQuery.trim().isNotEmpty;

  HomeUiState copyWith({
    HomeContentEntity? content,
    bool? isLoading,
    String? error,
    String? searchQuery,
    List<CategoryEntity>? searchCategories,
    List<ServicePreviewEntity>? searchServices,
    bool? isSearching,
    bool clearError = false,
  }) {
    return HomeUiState(
      content: content ?? this.content,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      searchCategories: searchCategories ?? this.searchCategories,
      searchServices: searchServices ?? this.searchServices,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

class HomeViewModel extends AsyncNotifier<HomeUiState> {
  @override
  Future<HomeUiState> build() async {
    final content = await ref.watch(homeContentProvider.future);
    return HomeUiState(content: content);
  }

  Future<void> refresh() async {
    ref.invalidate(homeContentProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final content = await ref.read(homeContentProvider.future);
      return HomeUiState(content: content);
    });
  }

  Future<void> onSearchChanged(String query) async {
    final current = state.value ?? const HomeUiState();
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(
          searchQuery: '',
          searchCategories: [],
          searchServices: [],
          isSearching: false,
          clearError: true,
        ),
      );
      return;
    }

    state = AsyncData(current.copyWith(searchQuery: query, isSearching: true));

    final repo = ref.read(homeRepositoryProvider);
    final categories = await repo.searchCategories(trimmed);
    final services = await repo.searchServices(trimmed);

    state = AsyncData(
      current.copyWith(
        searchQuery: query,
        searchCategories: categories,
        searchServices: services,
        isSearching: false,
      ),
    );
  }

  void clearSearch() => onSearchChanged('');
}

final homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, HomeUiState>(HomeViewModel.new);
