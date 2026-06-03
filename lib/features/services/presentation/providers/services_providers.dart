import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/services_local_datasource.dart';
import '../../data/repositories/services_repository_impl.dart';
import '../../domain/entities/service_entity.dart';
import '../../domain/repositories/services_repository.dart';

final servicesLocalDatasourceProvider = Provider<ServicesLocalDatasource>((ref) {
  return ServicesLocalDatasource();
});

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepositoryImpl(ref.watch(servicesLocalDatasourceProvider));
});

final servicesByCategoryProvider =
    FutureProvider.family<List<ServiceEntity>, String>((ref, categoryId) async {
  return ref.watch(servicesRepositoryProvider).getServicesByCategory(categoryId);
});

final serviceDetailProvider =
    FutureProvider.family<ServiceEntity, String>((ref, serviceId) async {
  return ref.watch(servicesRepositoryProvider).getServiceById(serviceId);
});

final categoryNameProvider = Provider.family<String?, String>((ref, categoryId) {
  return ref.watch(servicesRepositoryProvider).getCategoryName(categoryId);
});
