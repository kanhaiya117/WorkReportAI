import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/sales_chart.dart';
import '../../widgets/state_views.dart';
import '../../widgets/stat_card.dart';

class ManagerDashboardScreen extends ConsumerWidget {
  const ManagerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final companyId = user?.companyId;
    final statsAsync = companyId != null
        ? ref.watch(dashboardStatsProvider(companyId))
        : const AsyncValue.data(null);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tr('dashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            onPressed: () => context.push(AppRoutes.employeeInvite),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => LoadingView(message: l10n.tr('loading')),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (stats) {
          if (stats == null) {
            return const EmptyStateView(
              icon: Icons.dashboard_outlined,
              title: 'No data yet',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              if (companyId != null) {
                ref.invalidate(dashboardStatsProvider(companyId));
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppDateUtils.formatDate(DateTime.now()),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      StatCard(
                        title: l10n.tr('employees'),
                        value: '${stats.totalEmployees}',
                        icon: Icons.people,
                        color: AppColors.primary,
                      ),
                      StatCard(
                        title: l10n.tr('today_reports'),
                        value: '${stats.todaySubmittedReports}',
                        icon: Icons.assignment_turned_in,
                        color: AppColors.success,
                      ),
                      StatCard(
                        title: l10n.tr('pending_reports'),
                        value: '${stats.pendingReports}',
                        icon: Icons.pending_actions,
                        color: AppColors.warning,
                      ),
                      StatCard(
                        title: l10n.tr('total_sales'),
                        value: AppDateUtils.formatCurrency(
                          stats.totalSalesToday,
                        ),
                        icon: Icons.currency_rupee,
                        color: AppColors.accent,
                      ),
                      StatCard(
                        title: l10n.tr('total_visits'),
                        value: '${stats.totalVisitsToday}',
                        icon: Icons.location_on,
                        color: AppColors.info,
                      ),
                      StatCard(
                        title: l10n.tr('total_expenses'),
                        value: AppDateUtils.formatCurrency(
                          stats.totalExpensesToday,
                        ),
                        icon: Icons.receipt_long,
                        color: AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Weekly Sales / साप्ताहिक बिक्री',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SalesBarChart(
                        data: stats.weeklySales,
                        labels: const [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Team Ranking',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () =>
                            context.push(AppRoutes.employeePerformance),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...stats.employeePerformance
                      .take(5)
                      .map(
                        (e) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                '#${e.rank}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            title: Text(e.employeeName),
                            subtitle: Text(
                              '${e.totalVisits} visits | ${e.reportsSubmitted} reports',
                            ),
                            trailing: Text(
                              AppDateUtils.formatCurrency(e.totalSales),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.push(AppRoutes.subscription),
                    icon: const Icon(Icons.workspace_premium),
                    label: const Text('Upgrade Plan'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: l10n.tr('dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: l10n.tr('employees'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.tr('settings'),
          ),
        ],
        onTap: (i) {
          if (i == 1) context.push(AppRoutes.employeeInvite);
          if (i == 2) context.push(AppRoutes.settings);
        },
      ),
    );
  }
}
