import '../../domain/entities/report_entity.dart';
import 'model_parsers.dart';

class ReportModel {
  const ReportModel({
    required this.id,
    required this.employeeId,
    required this.companyId,
    required this.employeeName,
    required this.date,
    this.rawInput,
    this.language = 'en',
    this.clientVisits = 0,
    this.ordersReceived = 0,
    this.totalSales = 0,
    this.totalExpenses = 0,
    this.workSummary,
    this.pendingFollowUp,
    this.professionalReport,
    this.completedTasks = 0,
    this.pendingTasks = 0,
    this.nextFollowUpDate,
    this.remarks,
    this.visits = const [],
    this.expenseItems = const [],
    this.photoUrls = const [],
    this.status = 'draft',
    this.submittedAt,
    this.createdAt,
  });

  final String id;
  final String employeeId;
  final String companyId;
  final String employeeName;
  final DateTime date;
  final String? rawInput;
  final String language;
  final int clientVisits;
  final int ordersReceived;
  final double totalSales;
  final double totalExpenses;
  final String? workSummary;
  final String? pendingFollowUp;
  final String? professionalReport;
  final int completedTasks;
  final int pendingTasks;
  final DateTime? nextFollowUpDate;
  final String? remarks;
  final List<Map<String, dynamic>> visits;
  final List<Map<String, dynamic>> expenseItems;
  final List<String> photoUrls;
  final String status;
  final DateTime? submittedAt;
  final DateTime? createdAt;

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
    id: json['id'] as String,
    employeeId: json['employeeId'] as String,
    companyId: json['companyId'] as String,
    employeeName: json['employeeName'] as String? ?? '',
    date: parseRequiredModelDate(json['date']),
    rawInput: json['rawInput'] as String?,
    language: json['language'] as String? ?? 'en',
    clientVisits: json['clientVisits'] as int? ?? 0,
    ordersReceived: json['ordersReceived'] as int? ?? 0,
    totalSales: (json['totalSales'] as num?)?.toDouble() ?? 0,
    totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
    workSummary: json['workSummary'] as String?,
    pendingFollowUp: json['pendingFollowUp'] as String?,
    professionalReport: json['professionalReport'] as String?,
    completedTasks: (json['completedTasks'] as num?)?.toInt() ?? 0,
    pendingTasks: (json['pendingTasks'] as num?)?.toInt() ?? 0,
    nextFollowUpDate: parseModelDate(json['nextFollowUpDate']),
    remarks: json['remarks'] as String?,
    visits:
        (json['visits'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [],
    expenseItems:
        (json['expenseItems'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [],
    photoUrls:
        (json['photoUrls'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [],
    status: json['status'] as String? ?? 'draft',
    submittedAt: parseModelDate(json['submittedAt']),
    createdAt: parseModelDate(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'companyId': companyId,
    'employeeName': employeeName,
    'date': date.toIso8601String(),
    'rawInput': rawInput,
    'language': language,
    'clientVisits': clientVisits,
    'ordersReceived': ordersReceived,
    'totalSales': totalSales,
    'totalExpenses': totalExpenses,
    'workSummary': workSummary,
    'pendingFollowUp': pendingFollowUp,
    'professionalReport': professionalReport,
    'completedTasks': completedTasks,
    'pendingTasks': pendingTasks,
    'nextFollowUpDate': nextFollowUpDate?.toIso8601String(),
    'remarks': remarks,
    'visits': visits,
    'expenseItems': expenseItems,
    'photoUrls': photoUrls,
    'status': status,
    'submittedAt': submittedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
  };

  DailyReportEntity toEntity() => DailyReportEntity(
    id: id,
    employeeId: employeeId,
    companyId: companyId,
    employeeName: employeeName,
    date: date,
    rawInput: rawInput,
    language: language,
    clientVisits: clientVisits,
    ordersReceived: ordersReceived,
    totalSales: totalSales,
    totalExpenses: totalExpenses,
    workSummary: workSummary,
    pendingFollowUp: pendingFollowUp,
    professionalReport: professionalReport,
    completedTasks: completedTasks,
    pendingTasks: pendingTasks,
    nextFollowUpDate: nextFollowUpDate,
    remarks: remarks,
    visits: visits
        .map(
          (v) => ClientVisitEntity(
            clientName: v['clientName'] as String? ?? '',
            location: v['location'] as String?,
            purpose: v['purpose'] as String?,
            outcome: v['outcome'] as String?,
            amount: (v['amount'] as num?)?.toDouble(),
          ),
        )
        .toList(),
    expenseItems: expenseItems,
    photoUrls: photoUrls,
    status: ReportStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => ReportStatus.draft,
    ),
    submittedAt: submittedAt,
    createdAt: createdAt,
  );

  factory ReportModel.fromEntity(DailyReportEntity entity) => ReportModel(
    id: entity.id,
    employeeId: entity.employeeId,
    companyId: entity.companyId,
    employeeName: entity.employeeName,
    date: entity.date,
    rawInput: entity.rawInput,
    language: entity.language,
    clientVisits: entity.clientVisits,
    ordersReceived: entity.ordersReceived,
    totalSales: entity.totalSales,
    totalExpenses: entity.totalExpenses,
    workSummary: entity.workSummary,
    pendingFollowUp: entity.pendingFollowUp,
    professionalReport: entity.professionalReport,
    completedTasks: entity.completedTasks,
    pendingTasks: entity.pendingTasks,
    nextFollowUpDate: entity.nextFollowUpDate,
    remarks: entity.remarks,
    visits: entity.visits
        .map(
          (v) => {
            'clientName': v.clientName,
            'location': v.location,
            'purpose': v.purpose,
            'outcome': v.outcome,
            'amount': v.amount,
          },
        )
        .toList(),
    expenseItems: entity.expenseItems,
    photoUrls: entity.photoUrls,
    status: entity.status.name,
    submittedAt: entity.submittedAt,
    createdAt: entity.createdAt,
  );
}
