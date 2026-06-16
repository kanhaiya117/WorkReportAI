class AppConstants {
  AppConstants._();

  static const String appName = 'WorkReport AI';
  static const String appTagline = 'AI Daily Field Report + Manager Dashboard';

  // Subscription plans
  static const String planFree = 'free';
  static const String planStarter = 'starter';
  static const String planBusiness = 'business';
  static const String planPro = 'pro';

  static const Map<String, int> planEmployeeLimits = {
    planFree: 1,
    planStarter: 5,
    planBusiness: 20,
    planPro: -1, // unlimited
  };

  static const Map<String, double> planPrices = {
    planFree: 0,
    planStarter: 99,
    planBusiness: 299,
    planPro: 999,
  };

  // Hive boxes
  static const String hiveUserBox = 'user_box';
  static const String hiveReportBox = 'report_box';
  static const String hiveSettingsBox = 'settings_box';

  // Shared prefs keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyLocale = 'locale';
  static const String keyThemeMode = 'theme_mode';

  // Report reminder
  static const int reportReminderHour = 18;
  static const int reportReminderMinute = 0;

  // Company code length
  static const int companyCodeLength = 6;
}
