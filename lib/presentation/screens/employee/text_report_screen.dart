import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/app_button.dart';

class TextReportScreen extends ConsumerStatefulWidget {
  const TextReportScreen({super.key});

  @override
  ConsumerState<TextReportScreen> createState() => _TextReportScreenState();
}

class _TextReportScreenState extends ConsumerState<TextReportScreen> {
  final _controller = TextEditingController();
  String _selectedLang = 'hi';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isGenerating = ref.watch(reportNotifierProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('text_report'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                LanguageChip(
                  label: 'हिंदी',
                  isSelected: _selectedLang == 'hi',
                  onTap: () => setState(() => _selectedLang = 'hi'),
                ),
                const SizedBox(width: 8),
                LanguageChip(
                  label: 'ગુજરાતી',
                  isSelected: _selectedLang == 'gu',
                  onTap: () => setState(() => _selectedLang = 'gu'),
                ),
                const SizedBox(width: 8),
                LanguageChip(
                  label: 'English',
                  isSelected: _selectedLang == 'en',
                  onTap: () => setState(() => _selectedLang = 'en'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.info,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Example: Aaj 5 client visit kiye, 2 orders mile, total sales 35000 rupaye, 500 petrol expense hua.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: l10n.tr('type_report_hint'),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Generate with AI / AI से बनाएं',
              icon: Icons.auto_awesome,
              isLoading: isGenerating,
              onPressed: _controller.text.trim().isEmpty ? null : _generate,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generate() async {
    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null) return;

    final reports = await ref
        .read(reportNotifierProvider.notifier)
        .generateOptionsFromInput(
          rawInput: _controller.text.trim(),
          employeeId: user.id,
          companyId: user.companyId ?? '',
          employeeName: user.name,
          language: _selectedLang,
        );

    if (reports.isNotEmpty && mounted) {
      context.push(AppRoutes.reportPreview, extra: reports);
    }
  }
}
