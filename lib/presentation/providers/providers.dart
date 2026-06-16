import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local/local_datasource.dart';
import '../../data/datasources/remote/firebase_datasource.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/company_repository_impl.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../domain/repositories/repositories.dart';
import '../../services/ai/ai_service.dart';
import '../../services/ai/gemini_service.dart';
import '../../services/notification/notification_service.dart';
import '../../services/pdf/pdf_service.dart';
import '../../services/speech/speech_service.dart';

// Data sources
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource();
});

final firebaseAuthDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSource();
});

final firebaseCompanyDataSourceProvider = Provider<FirebaseCompanyDataSource>((
  ref,
) {
  return FirebaseCompanyDataSource();
});

final firebaseReportDataSourceProvider = Provider<FirebaseReportDataSource>((
  ref,
) {
  return FirebaseReportDataSource();
});

final firebaseAttendanceDataSourceProvider =
    Provider<FirebaseAttendanceDataSource>((ref) {
      return FirebaseAttendanceDataSource();
    });

// Repositories
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(firebaseAuthDataSourceProvider),
    ref.watch(localDataSourceProvider),
  );
});

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepositoryImpl(
    ref.watch(firebaseCompanyDataSourceProvider),
    ref.watch(firebaseAuthDataSourceProvider),
  );
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(
    ref.watch(firebaseReportDataSourceProvider),
    ref.watch(localDataSourceProvider),
  );
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(
    ref.watch(firebaseAttendanceDataSourceProvider),
  );
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    ref.watch(firebaseCompanyDataSourceProvider),
    ref.watch(firebaseReportDataSourceProvider),
  );
});

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepositoryImpl(
    ref.watch(firebaseCompanyDataSourceProvider),
  );
});

// Services
final aiServiceProvider = Provider<AiService>((ref) => GeminiService());
final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
final speechServiceProvider = Provider<SpeechService>((ref) => SpeechService());
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
