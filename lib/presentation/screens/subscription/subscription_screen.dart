import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/subscription_entity.dart';
import '../../providers/auth_provider.dart';
import '../../../core/network/result.dart';
import '../../providers/providers.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final subAsync = user?.companyId != null
        ? ref.watch(_subscriptionProvider(user!.companyId!))
        : const AsyncValue<SubscriptionEntity?>.data(null);

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: subAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (current) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Choose the right plan for your team',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              _PlanCard(
                plan: AppConstants.planFree,
                title: 'Free',
                price: 0,
                employees: 1,
                features: const ['1 Employee', 'Daily Reports', 'Basic PDF'],
                isCurrent: current?.plan == AppConstants.planFree,
                onSelect: () =>
                    _upgrade(ref, user!.companyId!, AppConstants.planFree),
              ),
              _PlanCard(
                plan: AppConstants.planStarter,
                title: 'Starter',
                price: 99,
                employees: 5,
                features: const [
                  '5 Employees',
                  'AI Weekly Summary',
                  'Expense Tracking',
                  'PDF Export',
                ],
                isCurrent: current?.plan == AppConstants.planStarter,
                isPopular: true,
                onSelect: () =>
                    _upgrade(ref, user!.companyId!, AppConstants.planStarter),
              ),
              _PlanCard(
                plan: AppConstants.planBusiness,
                title: 'Business',
                price: 299,
                employees: 20,
                features: const [
                  '20 Employees',
                  'AI Monthly Analysis',
                  'Team Ranking',
                  'Advanced Dashboard',
                  'Auto Email Reports',
                ],
                isCurrent: current?.plan == AppConstants.planBusiness,
                onSelect: () =>
                    _upgrade(ref, user!.companyId!, AppConstants.planBusiness),
              ),
              _PlanCard(
                plan: AppConstants.planPro,
                title: 'Pro',
                price: 999,
                employees: -1,
                features: const [
                  'Unlimited Employees',
                  'Multi-branch Support',
                  'Unlimited PDF Exports',
                  'Priority Support',
                  'All Premium Features',
                ],
                isCurrent: current?.plan == AppConstants.planPro,
                onSelect: () =>
                    _upgrade(ref, user!.companyId!, AppConstants.planPro),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _upgrade(WidgetRef ref, String companyId, String plan) async {
    final limit = AppConstants.planEmployeeLimits[plan] ?? 1;
    await ref
        .read(subscriptionRepositoryProvider)
        .updateSubscription(
          SubscriptionEntity(
            id: companyId,
            companyId: companyId,
            plan: plan,
            employeeLimit: limit,
            price: AppConstants.planPrices[plan] ?? 0,
          ),
        );
    ref.invalidate(_subscriptionProvider(companyId));
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.title,
    required this.price,
    required this.employees,
    required this.features,
    required this.isCurrent,
    required this.onSelect,
    this.isPopular = false,
  });

  final String plan;
  final String title;
  final double price;
  final int employees;
  final List<String> features;
  final bool isCurrent;
  final bool isPopular;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCurrent
              ? AppColors.primary
              : isPopular
              ? AppColors.accent
              : AppColors.divider,
          width: isCurrent || isPopular ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isPopular) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Popular',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
                const Spacer(),
                if (isCurrent)
                  const Chip(
                    label: Text('Current', style: TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.primary,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              price == 0 ? 'Free' : '₹${price.toInt()}/month',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              employees == -1 ? 'Unlimited employees' : '$employees employees',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check, size: 16, color: AppColors.success),
                    const SizedBox(width: 8),
                    Text(f),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!isCurrent)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onSelect,
                  child: Text(price == 0 ? 'Select Free' : 'Upgrade'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final _subscriptionProvider =
    FutureProvider.family<SubscriptionEntity?, String>((ref, companyId) async {
      final result = await ref
          .read(subscriptionRepositoryProvider)
          .getSubscription(companyId);
      return result.when(success: (s) => s, error: (_) => null);
    });
