import 'package:flutter/material.dart';

import '../../domain/entities/service_preview_entity.dart';
import 'recommended_service_card.dart';
import 'section_header.dart';
/// Responsive grid for the Recommended for you section.
class RecommendedServicesSection extends StatelessWidget {
  const RecommendedServicesSection({
    super.key,
    required this.services,
    required this.onServiceTap,
  });

  final List<ServicePreviewEntity> services;
  final void Function(ServicePreviewEntity service) onServiceTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sectionWidth = RecommendedLayout.containerWidth(constraints.maxWidth);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: sectionWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'Recommended for you',
                    subtitle: 'Based on popular bookings',
                  ),
                  RecommendedServicesGrid(
                    services: services,
                    onServiceTap: onServiceTap,
                    sectionWidth: sectionWidth,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class RecommendedServicesGrid extends StatelessWidget {
  const RecommendedServicesGrid({
    super.key,
    required this.services,
    required this.onServiceTap,
    required this.sectionWidth,
  });

  final List<ServicePreviewEntity> services;
  final void Function(ServicePreviewEntity service) onServiceTap;
  final double sectionWidth;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = RecommendedLayout.crossAxisCountFor(sectionWidth);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: RecommendedLayout.gridSpacing,
        crossAxisSpacing: RecommendedLayout.gridSpacing,
        mainAxisExtent: RecommendedLayout.cardHeight,
      ),
      itemBuilder: (context, index) {
        final service = services[index];
        return RecommendedServiceCard(
          service: service,
          onTap: () => onServiceTap(service),
        );
      },
    );
  }
}
