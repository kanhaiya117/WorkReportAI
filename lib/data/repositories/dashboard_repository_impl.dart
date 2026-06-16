import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote/firebase_datasource.dart';
import '../models/company_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._companyRemote, this._reportRemote);

  final FirebaseCompanyDataSource _companyRemote;
  final FirebaseReportDataSource _reportRemote;

  @override
  Future<Result<DashboardStatsEntity>> getDashboardStats(
    String companyId,
  ) async {
    try {
      final employees = await _companyRemote.getEmployees(companyId);
      final reports = await _reportRemote.getCompanyReports(companyId);
      final today = DateTime.now();

      final todayReports = reports.where((r) {
        return AppDateUtils.isSameDay(r.date, today);
      }).toList();

      final submittedToday = todayReports
          .where((r) => r.status == 'submitted')
          .length;

      final performanceMap = <String, EmployeePerformanceEntity>{};
      for (final emp in employees) {
        performanceMap[emp.id] = EmployeePerformanceEntity(
          employeeId: emp.id,
          employeeName: emp.name,
        );
      }

      for (final report in reports) {
        final perf = performanceMap[report.employeeId];
        if (perf != null) {
          performanceMap[report.employeeId] = EmployeePerformanceEntity(
            employeeId: perf.employeeId,
            employeeName: perf.employeeName,
            totalSales: perf.totalSales + report.totalSales,
            totalVisits: perf.totalVisits + report.clientVisits,
            reportsSubmitted:
                perf.reportsSubmitted + (report.status == 'submitted' ? 1 : 0),
          );
        }
      }

      final performance = performanceMap.values.toList()
        ..sort((a, b) => b.totalSales.compareTo(a.totalSales));
      final ranked = performance.asMap().entries.map((e) {
        return EmployeePerformanceEntity(
          employeeId: e.value.employeeId,
          employeeName: e.value.employeeName,
          totalSales: e.value.totalSales,
          totalVisits: e.value.totalVisits,
          reportsSubmitted: e.value.reportsSubmitted,
          rank: e.key + 1,
        );
      }).toList();

      // Weekly sales (last 7 days)
      final weeklySales = List.generate(7, (i) {
        final day = today.subtract(Duration(days: 6 - i));
        return reports
            .where((r) => AppDateUtils.isSameDay(r.date, day))
            .fold<double>(0, (sum, r) => sum + r.totalSales);
      });

      return Success(
        DashboardStatsEntity(
          totalEmployees: employees.length,
          todaySubmittedReports: submittedToday,
          pendingReports: employees.length - submittedToday,
          totalSalesToday: todayReports.fold<double>(
            0,
            (s, r) => s + r.totalSales,
          ),
          totalVisitsToday: todayReports.fold<int>(
            0,
            (s, r) => s + r.clientVisits,
          ),
          totalExpensesToday: todayReports.fold<double>(
            0,
            (s, r) => s + r.totalExpenses,
          ),
          weeklySales: weeklySales,
          employeePerformance: ranked,
        ),
      );
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl(this._companyRemote);

  final FirebaseCompanyDataSource _companyRemote;

  @override
  Future<Result<SubscriptionEntity>> getSubscription(String companyId) async {
    try {
      final company = await _companyRemote.getCompany(companyId);
      final limit = AppConstants.planEmployeeLimits[company.plan] ?? 1;
      return Success(
        SubscriptionEntity(
          id: companyId,
          companyId: companyId,
          plan: company.plan,
          employeeLimit: limit,
          price: AppConstants.planPrices[company.plan] ?? 0,
          isActive: true,
        ),
      );
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateSubscription(
    SubscriptionEntity subscription,
  ) async {
    try {
      final company = await _companyRemote.getCompany(subscription.companyId);
      await _companyRemote.updateCompany(
        CompanyModel(
          id: company.id,
          name: company.name,
          code: company.code,
          ownerId: company.ownerId,
          plan: subscription.plan,
          employeeCount: company.employeeCount,
        ),
      );
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> canAddEmployee(String companyId) async {
    try {
      final company = await _companyRemote.getCompany(companyId);
      final limit = AppConstants.planEmployeeLimits[company.plan] ?? 1;
      if (limit == -1) return const Success(true);
      return Success(company.employeeCount < limit);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
