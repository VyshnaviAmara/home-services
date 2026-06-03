import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_content_entity.dart';
import '../../domain/entities/service_preview_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._local);

  final HomeLocalDatasource _local;

  @override
  Future<HomeContentEntity> getHomeContent() => _local.getHomeContent();

  @override
  Future<List<CategoryEntity>> searchCategories(String query) async {
    return _local.filterCategories(query);
  }

  @override
  Future<List<ServicePreviewEntity>> searchServices(String query) async {
    return _local.filterServices(query);
  }
}
