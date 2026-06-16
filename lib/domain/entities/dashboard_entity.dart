import 'package:equatable/equatable.dart';

/// Aggregated dashboard metrics for manager view.
class DashboardStatsEntity extends Equatable {
  const DashboardStatsEntity({
    this.totalEmployees = 0,
    this.todaySubmittedReports = 0,
    this.pendingReports = 0,
    this.totalSalesToday = 0,
    this.totalVisitsToday = 0,
    this.totalExpensesToday = 0,
    this.weeklySales = const [],
    this.monthlySales = const [],
    this.employeePerformance = const [],
    this.attendanceToday = const {},
  });

  final int totalEmployees;
  final int todaySubmittedReports;
  final int pendingReports;
  final double totalSalesToday;
  final int totalVisitsToday;
  final double totalExpensesToday;
  final List<double> weeklySales;
  final List<double> monthlySales;
  final List<EmployeePerformanceEntity> employeePerformance;
  final Map<String, String> attendanceToday;

  @override
  List<Object?> get props => [
    totalEmployees,
    todaySubmittedReports,
    pendingReports,
    totalSalesToday,
    totalVisitsToday,
    totalExpensesToday,
    weeklySales,
    monthlySales,
    employeePerformance,
    attendanceToday,
  ];
}

class EmployeePerformanceEntity extends Equatable {
  const EmployeePerformanceEntity({
    required this.employeeId,
    required this.employeeName,
    this.totalSales = 0,
    this.totalVisits = 0,
    this.reportsSubmitted = 0,
    this.rank = 0,
  });

  final String employeeId;
  final String employeeName;
  final double totalSales;
  final int totalVisits;
  final int reportsSubmitted;
  final int rank;

  @override
  List<Object?> get props => [
    employeeId,
    employeeName,
    totalSales,
    totalVisits,
    reportsSubmitted,
    rank,
  ];
}
