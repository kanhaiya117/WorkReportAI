import '../../core/network/result.dart';
import '../entities/attendance_entity.dart';
import '../entities/company_entity.dart';
import '../entities/dashboard_entity.dart';
import '../entities/employee_entity.dart';
import '../entities/report_entity.dart';
import '../entities/subscription_entity.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<UserEntity>> signInWithEmail(String email, String password);
  Future<Result<UserEntity>> signUpWithEmail(
    String email,
    String password,
    String name,
    UserRole role,
  );
  Future<Result<UserEntity>> updateUserRole(UserRole role);
  Future<Result<void>> signOut();
  Future<Result<UserEntity?>> getCurrentUser();
  Stream<UserEntity?> authStateChanges();
}

abstract class CompanyRepository {
  Future<Result<CompanyEntity>> createCompany(CompanyEntity company);
  Future<Result<CompanyEntity>> getCompany(String companyId);
  Future<Result<CompanyEntity>> getCompanyByCode(String code);
  Future<Result<void>> updateCompany(CompanyEntity company);
  Future<Result<List<EmployeeEntity>>> getEmployees(String companyId);
  Future<Result<EmployeeEntity>> addEmployee(EmployeeEntity employee);
  Future<Result<void>> joinCompany(String userId, String companyCode);
}

abstract class ReportRepository {
  Future<Result<DailyReportEntity>> createReport(DailyReportEntity report);
  Future<Result<DailyReportEntity>> updateReport(DailyReportEntity report);
  Future<Result<DailyReportEntity>> submitReport(String reportId);
  Future<Result<List<DailyReportEntity>>> getEmployeeReports(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<Result<List<DailyReportEntity>>> getCompanyReports(
    String companyId, {
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<Result<DailyReportEntity?>> getTodayReport(String employeeId);
}

abstract class AttendanceRepository {
  Future<Result<AttendanceEntity>> checkIn(AttendanceEntity attendance);
  Future<Result<AttendanceEntity>> checkOut(String attendanceId);
  Future<Result<AttendanceEntity?>> getTodayAttendance(String employeeId);
  Future<Result<List<AttendanceEntity>>> getAttendanceHistory(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  });
}

abstract class DashboardRepository {
  Future<Result<DashboardStatsEntity>> getDashboardStats(String companyId);
}

abstract class SubscriptionRepository {
  Future<Result<SubscriptionEntity>> getSubscription(String companyId);
  Future<Result<void>> updateSubscription(SubscriptionEntity subscription);
  Future<Result<bool>> canAddEmployee(String companyId);
}
