import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/state_views.dart';

class EmployeePerformanceScreen extends ConsumerWidget {
  const EmployeePerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final companyId = user?.companyId;
    final statsAsync = companyId != null
        ? ref.watch(dashboardStatsProvider(companyId))
        : const AsyncValue.data(null);

    return Scaffold(
      appBar: AppBar(title: const Text('Employee Performance')),
      body: statsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (stats) {
          if (stats == null) {
            return const EmptyStateView(
              icon: Icons.people_outline,
              title: 'No performance data',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: stats.employeePerformance.length,
            itemBuilder: (_, i) {
              final emp = stats.employeePerformance[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors
                        .chartColors[i % AppColors.chartColors.length]
                        .withValues(alpha: 0.2),
                    child: Text(
                      '${emp.rank}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(emp.employeeName),
                  subtitle: Text('${emp.reportsSubmitted} reports submitted'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _metric(
                            'Sales',
                            AppDateUtils.formatCurrency(emp.totalSales),
                          ),
                          _metric('Visits', '${emp.totalVisits}'),
                          _metric('Reports', '${emp.reportsSubmitted}'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
