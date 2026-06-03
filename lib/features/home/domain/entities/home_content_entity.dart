import 'package:equatable/equatable.dart';

import 'category_entity.dart';
import 'service_preview_entity.dart';

class HomeContentEntity extends Equatable {
  const HomeContentEntity({
    required this.categories,
    required this.featuredServices,
    required this.recommendedServices,
  });

  final List<CategoryEntity> categories;
  final List<ServicePreviewEntity> featuredServices;
  final List<ServicePreviewEntity> recommendedServices;

  @override
  List<Object?> get props => [categories, featuredServices, recommendedServices];
}
