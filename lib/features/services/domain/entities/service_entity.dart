import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/service_preview_entity.dart';
import 'review_entity.dart';

class ServiceEntity extends Equatable {
  const ServiceEntity({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.benefits,
    required this.reviews,
    this.isFeatured = false,
  });

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<String> benefits;
  final List<ReviewEntity> reviews;
  final bool isFeatured;

  String get durationLabel {
    if (durationMinutes < 60) return '$durationMinutes min';
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  ServicePreviewEntity toPreview() => ServicePreviewEntity(
        id: id,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        durationMinutes: durationMinutes,
        rating: rating,
        reviewCount: reviewCount,
        imageUrl: imageUrl,
        isFeatured: isFeatured,
      );

  @override
  List<Object?> get props => [
        id,
        categoryId,
        name,
        description,
        price,
        durationMinutes,
        rating,
        reviewCount,
        imageUrl,
        benefits,
        reviews,
        isFeatured,
      ];
}
