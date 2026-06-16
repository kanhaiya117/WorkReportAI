import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/firebase_datasource.dart';
import '../models/report_model.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._remote, this._local);

  final FirebaseReportDataSource _remote;
  final LocalDataSource _local;

  @override
  Future<Result<DailyReportEntity>> createReport(
    DailyReportEntity report,
  ) async {
    try {
      final model = ReportModel.fromEntity(report);
      final created = await _remote.createReport(model);
      await _local.cacheReport(created);
      return Success(created.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DailyReportEntity>> updateReport(
    DailyReportEntity report,
  ) async {
    try {
      final model = ReportModel.fromEntity(report);
      final updated = await _remote.updateReport(model);
      await _local.cacheReport(updated);
      return Success(updated.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DailyReportEntity>> submitReport(String reportId) async {
    try {
      final reports = _local.getCachedReports();
      final report = reports.firstWhere((r) => r.id == reportId);
      final submitted = ReportModel(
        id: report.id,
        employeeId: report.employeeId,
        companyId: report.companyId,
        employeeName: report.employeeName,
        date: report.date,
        rawInput: report.rawInput,
        language: report.language,
        clientVisits: report.clientVisits,
        ordersReceived: report.ordersReceived,
        totalSales: report.totalSales,
        totalExpenses: report.totalExpenses,
        workSummary: report.workSummary,
        pendingFollowUp: report.pendingFollowUp,
        professionalReport: report.professionalReport,
        completedTasks: report.completedTasks,
        pendingTasks: report.pendingTasks,
        nextFollowUpDate: report.nextFollowUpDate,
        remarks: report.remarks,
        visits: report.visits,
        expenseItems: report.expenseItems,
        photoUrls: report.photoUrls,
        status: 'submitted',
        submittedAt: DateTime.now(),
        createdAt: report.createdAt,
      );
      final updated = await _remote.updateReport(submitted);
      await _local.cacheReport(updated);
      return Success(updated.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DailyReportEntity>>> getEmployeeReports(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final reports = await _remote.getEmployeeReports(
        employeeId,
        startDate: startDate,
        endDate: endDate,
      );
      for (final r in reports) {
        await _local.cacheReport(r);
      }
      return Success(reports.map((r) => r.toEntity()).toList());
    } catch (e) {
      final cached = _local
          .getCachedReports()
          .where((r) => r.employeeId == employeeId)
          .map((r) => r.toEntity())
          .toList();
      if (cached.isNotEmpty) return Success(cached);
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DailyReportEntity>>> getCompanyReports(
    String companyId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final reports = await _remote.getCompanyReports(
        companyId,
        startDate: startDate,
        endDate: endDate,
      );
      return Success(reports.map((r) => r.toEntity()).toList());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DailyReportEntity?>> getTodayReport(String employeeId) async {
    try {
      final report = await _remote.getTodayReport(employeeId);
      if (report != null) await _local.cacheReport(report);
      return Success(report?.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
