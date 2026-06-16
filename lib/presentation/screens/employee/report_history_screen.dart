import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/state_views.dart';

class ReportHistoryScreen extends ConsumerWidget {
  const ReportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final reportsAsync = user != null
        ? ref.watch(employeeReportsProvider(user.id))
        : const AsyncValue.data(<dynamic>[]);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('history'))),
      body: reportsAsync.when(
        loading: () => LoadingView(message: l10n.tr('loading')),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (reports) {
          if (reports.isEmpty) {
            return EmptyStateView(
              icon: Icons.description_outlined,
              title: l10n.tr('no_reports'),
              subtitle: 'Submit your first daily report',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (_, i) {
              final report = reports[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: report.isSubmitted
                        ? AppColors.success.withValues(alpha: 0.15)
                        : AppColors.warning.withValues(alpha: 0.15),
                    child: Icon(
                      report.isSubmitted ? Icons.check : Icons.pending,
                      color: report.isSubmitted
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                  title: Text(AppDateUtils.formatDate(report.date)),
                  subtitle: Text(
                    'Visits: ${report.clientVisits} | Sales: ${AppDateUtils.formatCurrency(report.totalSales)}',
                  ),
                  trailing: Text(
                    report.status.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: report.isSubmitted
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
