import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_content_width.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/mock_bookings_provider.dart';
import '../widgets/booking_card.dart';
import '../widgets/empty_bookings_view.dart';

import '../../../../core/theme/semantic_colors.dart';
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingBookingsProvider);
    final completed = ref.watch(completedBookingsProvider);
    final cancelled = ref.watch(cancelledBookingsProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = ResponsiveContentWidth.maxWidthFor(constraints.maxWidth);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: contentWidth,
            height: constraints.maxHeight,
            child: DefaultTabController(
              length: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(0, 16, 0, 8),
                    child: _BookingsPageHeader(),
                  ),
                  TabBar(
                    labelColor: AppColors.primary,
                    unselectedLabelColor: context.semantic.textSecondary,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 3,
                    dividerColor: context.semantic.border,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    tabs: const [
                      Tab(text: 'Upcoming'),
                      Tab(text: 'Completed'),
                      Tab(text: 'Cancelled'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _BookingsTabList(
                          bookings: upcoming,
                          emptyType: BookingsEmptyType.upcoming,
                        ),
                        _BookingsTabList(
                          bookings: completed,
                          emptyType: BookingsEmptyType.completed,
                        ),
                        _BookingsTabList(
                          bookings: cancelled,
                          emptyType: BookingsEmptyType.cancelled,
                        ),
                      ],
                    ),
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

class _BookingsPageHeader extends StatelessWidget {
  const _BookingsPageHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'My Bookings',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.semantic.textPrimary,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Track and manage your service bookings',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: context.semantic.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _BookingsTabList extends StatelessWidget {
  const _BookingsTabList({
    required this.bookings,
    required this.emptyType,
  });

  final List<BookingEntity> bookings;
  final BookingsEmptyType emptyType;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyBookingsView(type: emptyType);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) => BookingCard(booking: bookings[index]),
    );
  }
}
