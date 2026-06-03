import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/home_local_datasource.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/home_content_entity.dart';
import '../../domain/repositories/home_repository.dart';

final homeLocalDatasourceProvider = Provider<HomeLocalDatasource>((ref) {
  return HomeLocalDatasource();
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(ref.watch(homeLocalDatasourceProvider));
});

final homeContentProvider = FutureProvider<HomeContentEntity>((ref) async {
  return ref.watch(homeRepositoryProvider).getHomeContent();
});
