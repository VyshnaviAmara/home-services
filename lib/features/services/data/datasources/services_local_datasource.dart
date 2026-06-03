import '../../domain/entities/service_entity.dart';
import 'services_catalog.dart';

class ServicesLocalDatasource {
  Future<List<ServiceEntity>> getServicesByCategory(String categoryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return ServicesCatalog.all
        .where((s) => s.categoryId == categoryId)
        .toList(growable: false);
  }

  Future<ServiceEntity> getServiceById(String serviceId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    for (final service in ServicesCatalog.all) {
      if (service.id == serviceId) return service;
    }
    throw StateError('Service not found: $serviceId');
  }

  String? getCategoryName(String categoryId) => ServicesCatalog.categoryName(categoryId);

  List<ServiceEntity> get allServices => ServicesCatalog.all;
}
