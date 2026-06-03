class AppConstants {
  AppConstants._();

  static const String appName = 'Home Services';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';
  static const String servicesCollection = 'services';
  static const String bookingsCollection = 'bookings';
  static const String reviewsCollection = 'reviews';

  // Local storage keys
  static const String sessionUserIdKey = 'session_user_id';
  static const String sessionPhoneKey = 'session_phone';
  static const String themeModeKey = 'theme_mode';

  // India country code for phone auth
  static const String defaultCountryCode = '+91';
  static const int phoneNumberLength = 10;
  static const int otpLength = 6;

  // Booking statuses
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
}
