import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  const ReviewEntity({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String userName;
  final double rating;
  final String comment;
  final String createdAt;

  @override
  List<Object?> get props => [id, userName, rating, comment, createdAt];
}
