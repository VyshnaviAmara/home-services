import '../entities/service_entity.dart';

abstract class ServicesRepository {
  Future<List<ServiceEntity>> getServicesByCategory(String categoryId);
  Future<ServiceEntity> getServiceById(String serviceId);
  String? getCategoryName(String categoryId);
}
