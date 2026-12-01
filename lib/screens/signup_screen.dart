import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/icon_circle_button.dart';
import '../widgets/primary_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = AuthService.instance;

  bool loading = false;
  bool obscure = true;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await auth.signUpWithEmail(
        email: emailController.text,
        password: passwordController.text,
        displayName: nameController.text,
      );
      if (!mounted) return;
      await session.load();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        session.onboardingComplete ? AppRoutes.home : AppRoutes.onboarding,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => error = auth.mapError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _google() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await auth.signInWithGoogle();
      if (!mounted) return;
      await session.load();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        session.onboardingComplete ? AppRoutes.home : AppRoutes.onboarding,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => error = auth.mapError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            16,
            AppSpacing.pageMargin,
            24,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconCircleButton(
                icon: Icons.arrow_back,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 20),
            Text('Create account', style: AppTypography.displayLgMobile),
            const SizedBox(height: 8),
            Text(
              'Secure signup with Firebase. Your charts and palm scans stay tied to you.',
              style: AppTypography.bodyLg.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 28),
            Text('Full name', style: AppTypography.labelMd),
            const SizedBox(height: 6),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              style: AppTypography.bodyLg,
              decoration: const InputDecoration(hintText: 'Alex Rivera'),
            ),
            const SizedBox(height: 16),
            Text('Email', style: AppTypography.labelMd),
            const SizedBox(height: 6),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              style: AppTypography.bodyLg,
              decoration: const InputDecoration(hintText: 'you@email.com'),
            ),
            const SizedBox(height: 16),
            Text('Password', style: AppTypography.labelMd),
            const SizedBox(height: 6),
            TextField(
              controller: passwordController,
              obscureText: obscure,
              style: AppTypography.bodyLg,
              decoration: InputDecoration(
                hintText: 'At least 6 characters',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => obscure = !obscure),
                  icon: Icon(
                    obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                style: AppTypography.bodyMd.copyWith(color: AppColors.secondaryText),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: loading ? 'Creating…' : 'Create Account',
              onPressed: loading ? null : _submit,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: loading ? null : _google,
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: Text(
                'Sign up with Google',
                style: AppTypography.labelLg,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.onSurface,
                side: const BorderSide(color: AppColors.outline),
                shape: const StadiumBorder(),
                backgroundColor: AppColors.surfaceCard,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
