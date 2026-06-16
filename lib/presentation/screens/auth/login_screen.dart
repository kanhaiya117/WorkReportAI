import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/user_entity.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final notifier = ref.read(authNotifierProvider.notifier);
    String? error;

    try {
      if (_isSignUp) {
        error = await notifier.signUp(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
          UserRole.employee,
        );
      } else {
        error = await notifier.signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (error == null && mounted) {
      if (_isSignUp) {
        context.go(AppRoutes.roleSelection);
      } else {
        final user = ref.read(authNotifierProvider).valueOrNull;
        if (user?.companyId == null) {
          context.go(
            user?.isManager == true
                ? AppRoutes.companySetup
                : AppRoutes.joinCompany,
          );
        } else {
          context.go(
            user?.isManager == true
                ? AppRoutes.managerDashboard
                : AppRoutes.employeeHome,
          );
        }
      }
      return;
    }

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in,
                      size: 44,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    l10n.tr('app_name'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    l10n.tr('email_auth_only'),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 32),
                TabBar(
                  controller: _tabController,
                  onTap: (index) => setState(() => _isSignUp = index == 1),
                  labelColor: AppColors.primary,
                  tabs: [
                    Tab(text: l10n.tr('login')),
                    Tab(text: l10n.tr('signup')),
                  ],
                ),
                const SizedBox(height: 24),
                if (_isSignUp)
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.tr('full_name'),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        Validators.required(value, field: l10n.tr('full_name')),
                  ),
                if (_isSignUp) const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.tr('email'),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.tr('password'),
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: _isSignUp
                      ? l10n.tr('create_account')
                      : l10n.tr('login'),
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
