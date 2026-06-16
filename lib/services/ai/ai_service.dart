/// AI-generated report structure from raw employee input.
class AiReportResult {
  const AiReportResult({
    required this.clientVisits,
    required this.ordersReceived,
    required this.totalSales,
    required this.totalExpenses,
    required this.workSummary,
    required this.pendingFollowUp,
    required this.professionalReport,
    this.completedTasks = 0,
    this.pendingTasks = 0,
    this.nextFollowUpDate,
    this.detectedLanguage = 'en',
    this.expenseItems = const [],
    this.visitDetails = const [],
  });

  final int clientVisits;
  final int ordersReceived;
  final double totalSales;
  final double totalExpenses;
  final String workSummary;
  final String pendingFollowUp;
  final String professionalReport;
  final int completedTasks;
  final int pendingTasks;
  final DateTime? nextFollowUpDate;
  final String detectedLanguage;
  final List<Map<String, dynamic>> expenseItems;
  final List<Map<String, dynamic>> visitDetails;
}

/// Abstract AI service - swap implementations (OpenAI, Gemini, local).
abstract class AiService {
  Future<AiReportResult> generateDailyReport({
    required String rawInput,
    required String employeeName,
    String? language,
    DateTime? date,
  });

  Future<List<AiReportResult>> generateDailyReportOptions({
    required String rawInput,
    required String employeeName,
    String? language,
    DateTime? date,
  }) async {
    return [
      await generateDailyReport(
        rawInput: rawInput,
        employeeName: employeeName,
        language: language,
        date: date,
      ),
    ];
  }

  Future<String> generateWeeklySummary({
    required List<Map<String, dynamic>> reports,
    required String companyName,
  });

  Future<String> generateMonthlyAnalysis({
    required List<Map<String, dynamic>> reports,
    required String companyName,
  });
}
