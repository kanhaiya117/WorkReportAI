import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../../core/network/result.dart';
import '../../providers/providers.dart';

class EmployeeInviteScreen extends ConsumerWidget {
  const EmployeeInviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final companyAsync = user?.companyId != null
        ? ref.watch(_companyProvider(user!.companyId!))
        : const AsyncValue<dynamic>.data(null);

    return Scaffold(
      appBar: AppBar(title: const Text('Invite Employees')),
      body: companyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (company) {
          if (company == null) {
            return const Center(child: Text('No company found'));
          }
          final link = generateInviteLink(company.code);
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.people_outline,
                  size: 64,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  company.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 32),
                const Text('Company Code'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        company.code,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 10,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: company.code));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Code copied!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Invite Link'),
                const SizedBox(height: 8),
                SelectableText(
                  link,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    Share.share(
                      'Join ${company.name} on WorkReport AI!\nCode: ${company.code}\nLink: $link',
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share Invite'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

final _companyProvider = FutureProvider.family((ref, String companyId) async {
  final result = await ref
      .read(companyRepositoryProvider)
      .getCompany(companyId);
  return result.when(success: (c) => c, error: (_) => null);
});
