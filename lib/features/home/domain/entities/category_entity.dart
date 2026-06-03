import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.iconName,
    this.description = '',
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String iconName;
  final String description;
  final int sortOrder;

  @override
  List<Object?> get props => [id, name, iconName, description, sortOrder];
}
