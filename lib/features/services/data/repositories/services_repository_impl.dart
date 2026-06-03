import '../../domain/entities/service_entity.dart';
import '../../domain/repositories/services_repository.dart';
import '../datasources/services_local_datasource.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  ServicesRepositoryImpl(this._local);

  final ServicesLocalDatasource _local;

  @override
  Future<List<ServiceEntity>> getServicesByCategory(String categoryId) {
    return _local.getServicesByCategory(categoryId);
  }

  @override
  Future<ServiceEntity> getServiceById(String serviceId) {
    return _local.getServiceById(serviceId);
  }

  @override
  String? getCategoryName(String categoryId) => _local.getCategoryName(categoryId);
}
