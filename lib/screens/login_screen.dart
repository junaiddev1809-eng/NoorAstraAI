import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/astra_brand_mark.dart';
import '../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = AuthService.instance;

  bool loading = false;
  bool obscure = true;
  String? error;

  @override
  void dispose() {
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
      await auth.signInWithEmail(
        email: emailController.text,
        password: passwordController.text,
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
            32,
            AppSpacing.pageMargin,
            24,
          ),
          children: [
            const AstraBrandMark(),
            const SizedBox(height: 28),
            Text('Welcome back', style: AppTypography.displayLgMobile),
            const SizedBox(height: 8),
            Text(
              'Sign in to sync your Cosmic Map, palm readings, and AI Guide.',
              style: AppTypography.bodyLg.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 32),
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
                hintText: 'Your password',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => obscure = !obscure),
                  icon: Icon(
                    obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              onSubmitted: (_) => loading ? null : _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: loading
                    ? null
                    : () async {
                        final email = emailController.text.trim();
                        if (email.isEmpty) {
                          setState(() => error = 'Enter your email to reset password.');
                          return;
                        }
                        try {
                          final messenger = ScaffoldMessenger.of(context);
                          await auth.sendPasswordReset(email);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Password reset email sent.'),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          setState(() => error = auth.mapError(e));
                        }
                      },
                child: Text(
                  'Forgot password?',
                  style: AppTypography.labelMd.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error!,
                style: AppTypography.bodyMd.copyWith(color: AppColors.secondaryText),
              ),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: loading ? 'Signing in…' : 'Sign In',
              onPressed: loading ? null : _submit,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.outline)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.outline)),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: loading ? null : _google,
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: Text(
                'Continue with Google',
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
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'New to AllAstrologyAI?',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.of(context).pushNamed(AppRoutes.signup),
                  child: Text(
                    'Create account',
                    style: AppTypography.labelMd.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
