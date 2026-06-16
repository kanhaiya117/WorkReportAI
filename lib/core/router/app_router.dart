import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/report_entity.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/attendance/attendance_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/role_selection_screen.dart';
import '../../presentation/screens/company/company_setup_screen.dart';
import '../../presentation/screens/company/employee_invite_screen.dart';
import '../../presentation/screens/company/join_company_screen.dart';
import '../../presentation/screens/employee/employee_home_screen.dart';
import '../../presentation/screens/employee/report_history_screen.dart';
import '../../presentation/screens/employee/text_report_screen.dart';
import '../../presentation/screens/employee/voice_report_screen.dart';
import '../../presentation/screens/manager/employee_performance_screen.dart';
import '../../presentation/screens/manager/manager_dashboard_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/pdf/pdf_preview_screen.dart';
import '../../presentation/screens/report/report_preview_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/subscription/subscription_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const roleSelection = '/role-selection';
  static const companySetup = '/company-setup';
  static const joinCompany = '/join-company';
  static const employeeInvite = '/employee-invite';
  static const employeeHome = '/employee-home';
  static const voiceReport = '/voice-report';
  static const textReport = '/text-report';
  static const reportPreview = '/report-preview';
  static const reportHistory = '/report-history';
  static const managerDashboard = '/manager-dashboard';
  static const employeePerformance = '/employee-performance';
  static const attendance = '/attendance';
  static const subscription = '/subscription';
  static const settings = '/settings';
  static const pdfPreview = '/pdf-preview';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.companySetup,
        builder: (_, __) => const CompanySetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.joinCompany,
        builder: (_, __) => const JoinCompanyScreen(),
      ),
      GoRoute(
        path: AppRoutes.employeeInvite,
        builder: (_, __) => const EmployeeInviteScreen(),
      ),
      GoRoute(
        path: AppRoutes.employeeHome,
        builder: (_, __) => const EmployeeHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.voiceReport,
        builder: (_, __) => const VoiceReportScreen(),
      ),
      GoRoute(
        path: AppRoutes.textReport,
        builder: (_, __) => const TextReportScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportPreview,
        builder: (_, state) {
          final extra = state.extra;
          final reports = extra is List<DailyReportEntity>
              ? extra
              : [extra as DailyReportEntity];
          return ReportPreviewScreen(reports: reports);
        },
      ),
      GoRoute(
        path: AppRoutes.reportHistory,
        builder: (_, __) => const ReportHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.managerDashboard,
        builder: (_, __) => const ManagerDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.employeePerformance,
        builder: (_, __) => const EmployeePerformanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.attendance,
        builder: (_, __) => const AttendanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (_, __) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.pdfPreview,
        builder: (_, state) =>
            PdfPreviewScreen(pdfBytes: state.extra as Uint8List),
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final isSplash = state.matchedLocation == AppRoutes.splash;
      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final isLogin = state.matchedLocation == AppRoutes.login;
      final location = state.matchedLocation;
      final isPublic =
          isSplash ||
          isOnboarding ||
          isLogin ||
          location == AppRoutes.roleSelection;

      if (authState.isLoading && isSplash) return null;

      final user = authState.valueOrNull;
      if (user == null && !isPublic) return AppRoutes.login;
      if (user != null && (isLogin || isSplash)) {
        if (user.companyId == null) {
          return user.isManager
              ? AppRoutes.companySetup
              : AppRoutes.joinCompany;
        }
        return user.isManager
            ? AppRoutes.managerDashboard
            : AppRoutes.employeeHome;
      }
      if (user != null && !isPublic) {
        if (user.companyId == null) {
          final target = user.isManager
              ? AppRoutes.companySetup
              : AppRoutes.joinCompany;
          if (location != target) return target;
        } else {
          if (location == AppRoutes.companySetup ||
              location == AppRoutes.joinCompany) {
            return user.isManager
                ? AppRoutes.managerDashboard
                : AppRoutes.employeeHome;
          }
          if (!user.isManager &&
              (location == AppRoutes.managerDashboard ||
                  location == AppRoutes.employeeInvite ||
                  location == AppRoutes.employeePerformance)) {
            return AppRoutes.employeeHome;
          }
        }
      }
      return null;
    },
  );
});
