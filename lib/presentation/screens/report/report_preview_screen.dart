import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/company_entity.dart';
import '../../../domain/entities/report_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../providers/report_provider.dart';
import '../../widgets/app_button.dart';

class ReportPreviewScreen extends ConsumerStatefulWidget {
  const ReportPreviewScreen({super.key, required this.reports});

  final List<DailyReportEntity> reports;

  @override
  ConsumerState<ReportPreviewScreen> createState() =>
      _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends ConsumerState<ReportPreviewScreen> {
  bool _isSubmitting = false;
  int _selectedIndex = 0;

  DailyReportEntity get _selectedReport => widget.reports[_selectedIndex];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = _selectedReport;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('preview'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.reports.length > 1) ...[
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Option 1')),
                  ButtonSegment(value: 1, label: Text('Option 2')),
                ],
                selected: {_selectedIndex},
                onSelectionChanged: (value) {
                  setState(() => _selectedIndex = value.first);
                },
              ),
              const SizedBox(height: 16),
            ],
            _buildHeader(report),
            const SizedBox(height: 16),
            _buildStatsGrid(report),
            const SizedBox(height: 16),
            _buildStatusSection(report),
            const SizedBox(height: 16),
            _buildSection('Work Summary', report.workSummary ?? ''),
            if (report.pendingFollowUp != null)
              _buildSection('Pending Follow-up', report.pendingFollowUp!),
            const SizedBox(height: 16),
            _buildSection(
              'Professional Report',
              report.professionalReport ?? '',
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Submit Report / जमा करें',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.tr('share_whatsapp'),
              icon: Icons.share,
              isOutlined: true,
              onPressed: _shareAndSubmit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(DailyReportEntity report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.employeeName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              AppDateUtils.formatDate(report.date),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(DailyReportEntity report) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _statTile('Client Visits', '${report.clientVisits}', Icons.people),
        _statTile('Completed', '${report.completedTasks}', Icons.task_alt),
        _statTile('Pending', '${report.pendingTasks}', Icons.pending_actions),
        _statTile('Orders', '${report.ordersReceived}', Icons.shopping_cart),
        _statTile(
          'Sales',
          AppDateUtils.formatCurrency(report.totalSales),
          Icons.currency_rupee,
        ),
        _statTile(
          'Expenses',
          AppDateUtils.formatCurrency(report.totalExpenses),
          Icons.receipt,
        ),
      ],
    );
  }

  Widget _buildStatusSection(DailyReportEntity report) {
    final followUp = report.nextFollowUpDate == null
        ? 'Not specified'
        : AppDateUtils.formatDate(report.nextFollowUpDate!);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Work Status',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statusPill(
                    'Completed',
                    '${report.completedTasks}',
                    AppColors.success,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statusPill(
                    'Pending',
                    '${report.pendingTasks}',
                    AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Next follow-up: $followUp'),
          ],
        ),
      ),
    );
  }

  Widget _statusPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Text(content, style: const TextStyle(height: 1.5)),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final error = await ref
        .read(reportNotifierProvider.notifier)
        .submitReport(_selectedReport);
    setState(() => _isSubmitting = false);

    if (!mounted) return;
    if (error == null) {
      ref
          .read(notificationServiceProvider)
          .showReportSubmitted(_selectedReport.employeeName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).tr('report_submitted')),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _shareAndSubmit() async {
    setState(() => _isSubmitting = true);
    final error = await ref
        .read(reportNotifierProvider.notifier)
        .submitReport(_selectedReport);
    if (mounted) setState(() => _isSubmitting = false);

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
      return;
    }

    await Share.share(_selectedReport.professionalReport ?? '');
    ref
        .read(notificationServiceProvider)
        .showReportSubmitted(_selectedReport.employeeName);
  }
}
