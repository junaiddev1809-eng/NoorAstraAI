import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/astra_brand_mark.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'tradition_onboarding_screen.dart';

/// Routes users to Login, onboarding (once), or home based on auth + saved prefs.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.firebaseInitError});

  final String? firebaseInitError;

  @override
  Widget build(BuildContext context) {
    if (!DefaultFirebaseOptions.configured) {
      return const _FirebaseSetupScreen();
    }

    if (firebaseInitError != null) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AstraBrandMark(),
                const SizedBox(height: 24),
                Text('Firebase failed to start', style: AppTypography.headlineMd),
                const SizedBox(height: 12),
                Text(
                  firebaseInitError!,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Do a full rebuild (not hot reload):\nflutter run -d emulator-5554',
                  style: AppTypography.bodyMd,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      initialData: AuthService.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data ?? AuthService.instance.currentUser;
        if (user != null) {
          return const _PostAuthRouter();
        }
        return const LoginScreen();
      },
    );
  }
}

class _PostAuthRouter extends StatefulWidget {
  const _PostAuthRouter();

  @override
  State<_PostAuthRouter> createState() => _PostAuthRouterState();
}

class _PostAuthRouterState extends State<_PostAuthRouter> {
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = session.load().timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (session.onboardingComplete) {
          return const MainShell();
        }
        return const TraditionOnboardingScreen();
      },
    );
  }
}

class _FirebaseSetupScreen extends StatelessWidget {
  const _FirebaseSetupScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AstraBrandMark(),
              const SizedBox(height: 24),
              Text('Connect Firebase Auth', style: AppTypography.headlineMd),
              const SizedBox(height: 12),
              Text(
                'Firebase options are still placeholders.',
                style: AppTypography.bodyLg.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
