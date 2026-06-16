import 'package:equatable/equatable.dart';

enum ReportStatus { draft, submitted, approved, rejected }

class ClientVisitEntity extends Equatable {
  const ClientVisitEntity({
    required this.clientName,
    this.location,
    this.purpose,
    this.outcome,
    this.amount,
  });

  final String clientName;
  final String? location;
  final String? purpose;
  final String? outcome;
  final double? amount;

  @override
  List<Object?> get props => [clientName, location, purpose, outcome, amount];
}

class DailyReportEntity extends Equatable {
  const DailyReportEntity({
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
    this.status = ReportStatus.draft,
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
  final List<ClientVisitEntity> visits;
  final List<Map<String, dynamic>> expenseItems;
  final List<String> photoUrls;
  final ReportStatus status;
  final DateTime? submittedAt;
  final DateTime? createdAt;

  bool get isSubmitted => status == ReportStatus.submitted;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    companyId,
    employeeName,
    date,
    rawInput,
    language,
    clientVisits,
    ordersReceived,
    totalSales,
    totalExpenses,
    workSummary,
    pendingFollowUp,
    professionalReport,
    completedTasks,
    pendingTasks,
    nextFollowUpDate,
    remarks,
    visits,
    expenseItems,
    photoUrls,
    status,
    submittedAt,
    createdAt,
  ];
}
