import '../entities/category_entity.dart';
import '../entities/home_content_entity.dart';
import '../entities/service_preview_entity.dart';

abstract class HomeRepository {
  Future<HomeContentEntity> getHomeContent();
  Future<List<ServicePreviewEntity>> searchServices(String query);
  Future<List<CategoryEntity>> searchCategories(String query);
}
