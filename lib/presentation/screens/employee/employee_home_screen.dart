import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/network/result.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../providers/report_provider.dart';
import '../../widgets/stat_card.dart';

class EmployeeHomeScreen extends ConsumerWidget {
  const EmployeeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final todayReport = user != null
        ? ref.watch(_todayReportProvider(user.id))
        : const AsyncValue<dynamic>.data(null);

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.tr('welcome')}, ${user?.name ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppDateUtils.formatDate(DateTime.now()),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            todayReport.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const SizedBox(),
              data: (report) {
                final submitted = report != null;
                return Card(
                  color: submitted
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.warning.withValues(alpha: 0.1),
                  child: ListTile(
                    leading: Icon(
                      submitted ? Icons.check_circle : Icons.pending,
                      color: submitted ? AppColors.success : AppColors.warning,
                    ),
                    title: Text(
                      submitted
                          ? 'Report Submitted ✓'
                          : 'Report Pending / रिपोर्ट बाकी',
                    ),
                    subtitle: Text(
                      submitted
                          ? 'Sales: ${AppDateUtils.formatCurrency(report!.totalSales)}'
                          : 'Submit your daily report before 6 PM',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              l10n.tr('submit_report'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.mic_rounded,
                    label: l10n.tr('voice_report'),
                    color: AppColors.primary,
                    onTap: () => context.push(AppRoutes.voiceReport),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.edit_note_rounded,
                    label: l10n.tr('text_report'),
                    color: AppColors.accent,
                    onTap: () => context.push(AppRoutes.textReport),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: l10n.tr('attendance'),
                    value: 'Check In',
                    icon: Icons.fingerprint,
                    onTap: () => context.push(AppRoutes.attendance),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: l10n.tr('history'),
                    value: 'View',
                    icon: Icons.history,
                    onTap: () => context.push(AppRoutes.reportHistory),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: l10n.tr('history'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.fingerprint),
            label: l10n.tr('attendance'),
          ),
        ],
        onTap: (i) {
          if (i == 1) context.push(AppRoutes.reportHistory);
          if (i == 2) context.push(AppRoutes.attendance);
        },
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 12),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

final _todayReportProvider = FutureProvider.family((
  ref,
  String employeeId,
) async {
  final result = await ref
      .read(reportRepositoryProvider)
      .getTodayReport(employeeId);
  return result.when(success: (r) => r, error: (_) => null);
});
