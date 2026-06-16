import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/utils/date_utils.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/entities/company_entity.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/report_entity.dart';

class PdfService {
  Future<Uint8List> generateDailyReportPdf({
    required DailyReportEntity report,
    required CompanyEntity company,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _header(company.name, 'Daily Work Report'),
          pw.SizedBox(height: 20),
          _infoRow('Date', AppDateUtils.formatDate(report.date)),
          _infoRow('Employee', report.employeeName),
          pw.SizedBox(height: 16),
          _summaryCards(report),
          pw.SizedBox(height: 20),
          pw.Text(
            'Work Summary',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(report.workSummary ?? report.rawInput ?? '-'),
          if (report.pendingFollowUp != null) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Pending Follow-up',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(report.pendingFollowUp!),
          ],
          pw.SizedBox(height: 30),
          _footer(),
        ],
      ),
    );
    return pdf.save();
  }

  Future<Uint8List> generateDashboardPdf({
    required DashboardStatsEntity stats,
    required CompanyEntity company,
    required DateTime date,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _header(company.name, 'Manager Dashboard Report'),
          pw.SizedBox(height: 8),
          pw.Text('Date: ${AppDateUtils.formatDate(date)}'),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _statBox('Employees', '${stats.totalEmployees}'),
              _statBox('Reports Today', '${stats.todaySubmittedReports}'),
              _statBox('Pending', '${stats.pendingReports}'),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _statBox(
                'Sales',
                AppDateUtils.formatCurrency(stats.totalSalesToday),
              ),
              _statBox('Visits', '${stats.totalVisitsToday}'),
              _statBox(
                'Expenses',
                AppDateUtils.formatCurrency(stats.totalExpensesToday),
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Team Performance',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell('Rank', bold: true),
                  _cell('Employee', bold: true),
                  _cell('Sales', bold: true),
                  _cell('Visits', bold: true),
                ],
              ),
              ...stats.employeePerformance
                  .take(10)
                  .map(
                    (e) => pw.TableRow(
                      children: [
                        _cell('${e.rank}'),
                        _cell(e.employeeName),
                        _cell(AppDateUtils.formatCurrency(e.totalSales)),
                        _cell('${e.totalVisits}'),
                      ],
                    ),
                  ),
            ],
          ),
          pw.SizedBox(height: 30),
          _footer(),
        ],
      ),
    );
    return pdf.save();
  }

  Future<Uint8List> generateAttendancePdf({
    required List<AttendanceEntity> records,
    required CompanyEntity company,
    required String employeeName,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _header(company.name, 'Attendance Report'),
          _infoRow('Employee', employeeName),
          pw.SizedBox(height: 16),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell('Date', bold: true),
                  _cell('Check In', bold: true),
                  _cell('Check Out', bold: true),
                  _cell('Status', bold: true),
                ],
              ),
              ...records.map(
                (a) => pw.TableRow(
                  children: [
                    _cell(AppDateUtils.formatDate(a.date)),
                    _cell(
                      a.checkInTime != null
                          ? AppDateUtils.formatTime(a.checkInTime!)
                          : '-',
                    ),
                    _cell(
                      a.checkOutTime != null
                          ? AppDateUtils.formatTime(a.checkOutTime!)
                          : '-',
                    ),
                    _cell(a.status.name),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 30),
          _footer(),
        ],
      ),
    );
    return pdf.save();
  }

  pw.Widget _header(String company, String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          company,
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700),
        ),
        pw.Divider(thickness: 2),
      ],
    );
  }

  pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text(value),
        ],
      ),
    );
  }

  pw.Widget _summaryCards(DailyReportEntity report) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _statBox('Visits', '${report.clientVisits}'),
        _statBox('Orders', '${report.ordersReceived}'),
        _statBox('Sales', AppDateUtils.formatCurrency(report.totalSales)),
        _statBox('Expenses', AppDateUtils.formatCurrency(report.totalExpenses)),
      ],
    );
  }

  pw.Widget _statBox(String label, String value) {
    return pw.Container(
      width: 110,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _footer() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Signature: _______________'),
            pw.Text(
              'Generated by WorkReport AI',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey),
            ),
          ],
        ),
      ],
    );
  }
}
