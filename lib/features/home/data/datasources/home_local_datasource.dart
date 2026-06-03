import '../../../services/data/datasources/services_catalog.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_content_entity.dart';
import '../../domain/entities/service_preview_entity.dart';

/// Home feed backed by the shared services catalog.
class HomeLocalDatasource {
  Future<HomeContentEntity> getHomeContent() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final categories = ServicesCatalog.categoryMeta.entries
        .map(
          (e) => CategoryEntity(
            id: e.key,
            name: e.value.name,
            iconName: e.value.iconName,
            description: e.value.description,
            sortOrder: e.value.sortOrder,
          ),
        )
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final previews = ServicesCatalog.all.map((s) => s.toPreview()).toList();
    final featured = previews.where((s) => s.isFeatured).toList();
    final recommended = previews.where((s) => !s.isFeatured).toList();

    return HomeContentEntity(
      categories: List.unmodifiable(categories),
      featuredServices: featured,
      recommendedServices: recommended,
    );
  }

  List<ServicePreviewEntity> filterServices(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return ServicesCatalog.all
        .map((s) => s.toPreview())
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q),
        )
        .toList();
  }

  List<CategoryEntity> filterCategories(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return ServicesCatalog.categoryMeta.entries
        .where((e) => e.value.name.toLowerCase().contains(q))
        .map(
          (e) => CategoryEntity(
            id: e.key,
            name: e.value.name,
            iconName: e.value.iconName,
            description: e.value.description,
            sortOrder: e.value.sortOrder,
          ),
        )
        .toList();
  }
}
