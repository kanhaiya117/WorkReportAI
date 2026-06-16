import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/network/result.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../../services/ai/ai_service.dart';
import 'auth_provider.dart';
import 'providers.dart';

class ReportNotifier extends StateNotifier<AsyncValue<DailyReportEntity?>> {
  ReportNotifier(this._reportRepo, this._aiService)
    : super(const AsyncValue.data(null));

  final ReportRepository _reportRepo;
  final AiService _aiService;

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  Future<DailyReportEntity?> generateFromInput({
    required String rawInput,
    required String employeeId,
    required String companyId,
    required String employeeName,
    String? language,
  }) async {
    final options = await generateOptionsFromInput(
      rawInput: rawInput,
      employeeId: employeeId,
      companyId: companyId,
      employeeName: employeeName,
      language: language,
    );
    return options.isEmpty ? null : options.first;
  }

  Future<List<DailyReportEntity>> generateOptionsFromInput({
    required String rawInput,
    required String employeeId,
    required String companyId,
    required String employeeName,
    String? language,
  }) async {
    _isGenerating = true;
    state = const AsyncValue.loading();

    try {
      final aiResults = await _aiService.generateDailyReportOptions(
        rawInput: rawInput,
        employeeName: employeeName,
        language: language,
      );

      final reports = aiResults.take(2).map((aiResult) {
        return DailyReportEntity(
          id: const Uuid().v4(),
          employeeId: employeeId,
          companyId: companyId,
          employeeName: employeeName,
          date: DateTime.now(),
          rawInput: rawInput,
          language: aiResult.detectedLanguage,
          clientVisits: aiResult.clientVisits,
          ordersReceived: aiResult.ordersReceived,
          totalSales: aiResult.totalSales,
          totalExpenses: aiResult.totalExpenses,
          completedTasks: aiResult.completedTasks,
          pendingTasks: aiResult.pendingTasks,
          nextFollowUpDate: aiResult.nextFollowUpDate,
          workSummary: aiResult.workSummary,
          pendingFollowUp: aiResult.pendingFollowUp,
          professionalReport: aiResult.professionalReport,
          expenseItems: aiResult.expenseItems,
          visits: aiResult.visitDetails
              .map(
                (v) => ClientVisitEntity(
                  clientName: v['clientName'] as String? ?? '',
                  location: v['location'] as String?,
                  outcome: v['outcome'] as String?,
                ),
              )
              .toList(),
          createdAt: DateTime.now(),
        );
      }).toList();

      state = AsyncValue.data(reports.isEmpty ? null : reports.first);
      return reports;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return [];
    } finally {
      _isGenerating = false;
    }
  }

  Future<String?> submitReport(DailyReportEntity report) async {
    final createResult = await _reportRepo.createReport(report);
    return createResult.when(
      success: (created) async {
        final submitResult = await _reportRepo.submitReport(created.id);
        return submitResult.when(success: (_) => null, error: (f) => f.message);
      },
      error: (f) => f.message,
    );
  }
}

final reportNotifierProvider =
    StateNotifierProvider<ReportNotifier, AsyncValue<DailyReportEntity?>>((
      ref,
    ) {
      return ReportNotifier(
        ref.watch(reportRepositoryProvider),
        ref.watch(aiServiceProvider),
      );
    });

final employeeReportsProvider =
    FutureProvider.family<List<DailyReportEntity>, String>((
      ref,
      employeeId,
    ) async {
      final result = await ref
          .watch(reportRepositoryProvider)
          .getEmployeeReports(employeeId);
      return result.when(success: (reports) => reports, error: (_) => []);
    });

final dashboardStatsProvider = FutureProvider.family((
  ref,
  String companyId,
) async {
  final result = await ref
      .watch(dashboardRepositoryProvider)
      .getDashboardStats(companyId);
  return result.when(success: (stats) => stats, error: (_) => null);
});
