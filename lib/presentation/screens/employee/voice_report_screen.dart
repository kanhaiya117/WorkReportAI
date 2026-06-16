import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../providers/report_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/state_views.dart';

class VoiceReportScreen extends ConsumerStatefulWidget {
  const VoiceReportScreen({super.key});

  @override
  ConsumerState<VoiceReportScreen> createState() => _VoiceReportScreenState();
}

class _VoiceReportScreenState extends ConsumerState<VoiceReportScreen> {
  String _transcript = '';
  bool _isListening = false;
  String _selectedLang = 'hi';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reportState = ref.watch(reportNotifierProvider);
    final isGenerating = reportState.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('voice_report'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
            const Spacer(),
            GestureDetector(
              onTap: _toggleListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isListening ? 140 : 120,
                height: _isListening ? 140 : 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening ? AppColors.error : AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_isListening ? AppColors.error : AppColors.primary)
                              .withValues(alpha: 0.4),
                      blurRadius: 20,
                      spreadRadius: _isListening ? 8 : 2,
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.stop : Icons.mic,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isListening ? 'Listening... / सुन रहा है' : l10n.tr('speak_now'),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const Spacer(),
            if (_transcript.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(_transcript),
              ),
            const SizedBox(height: 24),
            if (isGenerating)
              LoadingView(message: l10n.tr('ai_generating'))
            else
              AppButton(
                label: 'Generate Report / रिपोर्ट बनाएं',
                icon: Icons.auto_awesome,
                onPressed: _transcript.isEmpty ? null : _generateReport,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleListening() async {
    final speech = ref.read(speechServiceProvider);
    if (_isListening) {
      await speech.stopListening();
      setState(() => _isListening = false);
    } else {
      final initialized = await speech.initialize();
      if (!initialized && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available')),
        );
        return;
      }
      setState(() => _isListening = true);
      await speech.startListening(
        localeId: speech.localeForLanguage(_selectedLang),
        onResult: (text) => setState(() => _transcript = text),
      );
    }
  }

  Future<void> _generateReport() async {
    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null) return;

    final reports = await ref
        .read(reportNotifierProvider.notifier)
        .generateOptionsFromInput(
          rawInput: _transcript,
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
