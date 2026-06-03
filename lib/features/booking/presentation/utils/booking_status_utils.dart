import '../../../../core/constants/app_constants.dart';

/// Display and tab grouping helpers for booking statuses.
class BookingStatusUtils {
  BookingStatusUtils._();

  static const upcomingStatuses = {
    AppConstants.statusPending,
    AppConstants.statusConfirmed,
    AppConstants.statusInProgress,
  };

  static bool isUpcoming(String status) => upcomingStatuses.contains(status);

  static bool isCompleted(String status) =>
      status == AppConstants.statusCompleted;

  static bool isCancelled(String status) =>
      status == AppConstants.statusCancelled;

  static bool isInProgress(String status) =>
      status == AppConstants.statusInProgress;

  static bool canTrack(String status) =>
      isUpcoming(status) && !isCancelled(status);

  static bool canReschedule(String status) =>
      (status == AppConstants.statusPending ||
          status == AppConstants.statusConfirmed) &&
      !isCancelled(status);

  static bool canCancel(String status) =>
      status == AppConstants.statusPending ||
      status == AppConstants.statusConfirmed;

  static String displayLabel(String status) {
    if (isInProgress(status)) return 'In Progress';
    if (isCompleted(status)) return 'Completed';
    if (isCancelled(status)) return 'Cancelled';
    if (isUpcoming(status)) return 'Upcoming';
    return status;
  }

  static int defaultTrackingStep(String status) {
    return switch (status) {
      AppConstants.statusPending => 1,
      AppConstants.statusConfirmed => 2,
      AppConstants.statusInProgress => 4,
      AppConstants.statusCompleted => 5,
      _ => 1,
    };
  }
}
