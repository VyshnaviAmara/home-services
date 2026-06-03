import 'package:flutter/material.dart';

class CategoryIcons {
  CategoryIcons._();

  static IconData fromName(String iconName) {
    return switch (iconName) {
      'ac_unit' => Icons.ac_unit_rounded,
      'cleaning_services' => Icons.cleaning_services_rounded,
      'plumbing' => Icons.plumbing_rounded,
      'electrical_services' => Icons.electrical_services_rounded,
      'format_paint' => Icons.format_paint_rounded,
      'pest_control' => Icons.pest_control_rounded,
      'kitchen' => Icons.kitchen_rounded,
      'spa' => Icons.spa_rounded,
      _ => Icons.home_repair_service_rounded,
    };
  }
}
