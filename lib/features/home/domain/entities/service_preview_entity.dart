import 'package:equatable/equatable.dart';

/// Lightweight service model for home cards (featured / recommended).
class ServicePreviewEntity extends Equatable {
  const ServicePreviewEntity({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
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
  final bool isFeatured;

  String get durationLabel {
    if (durationMinutes < 60) return '$durationMinutes min';
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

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
        isFeatured,
      ];
}
