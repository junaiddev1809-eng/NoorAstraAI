import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'navigation/app_routes.dart';
import 'screens/ai_guide_chat_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/birth_details_screen.dart';
import 'screens/hand_scan_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/palm_analyzing_screen.dart';
import 'screens/palm_reading_results_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/tradition_onboarding_screen.dart';
import 'services/session_store.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav_dock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Avoid white-screen hang when emulator/font CDN is slow/offline.
  GoogleFonts.config.allowRuntimeFetching = false;

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  String? firebaseError;
  if (DefaultFirebaseOptions.configured) {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(const Duration(seconds: 12));
      }
      debugPrint('Firebase ready: ${DefaultFirebaseOptions.currentPlatform.projectId}');
    } catch (e, st) {
      firebaseError = e.toString();
      debugPrint('Firebase.initializeApp failed: $e\n$st');
    }
  }

  try {
    await session.load().timeout(const Duration(seconds: 3));
  } catch (_) {
    // Continue with in-memory defaults
  }

  runApp(AstraVedaApp(firebaseInitError: firebaseError));
}

class AstraVedaApp extends StatelessWidget {
  const AstraVedaApp({super.key, this.firebaseInitError});

  final String? firebaseInitError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AllAstrologyAI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.auth,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.auth:
            return _fade(
              AuthGate(firebaseInitError: firebaseInitError),
              settings,
            );
          case AppRoutes.login:
            return _fade(const LoginScreen(), settings);
          case AppRoutes.signup:
            return _fade(const SignupScreen(), settings);
          case AppRoutes.onboarding:
            return _fade(const TraditionOnboardingScreen(), settings);
          case AppRoutes.birthDetails:
            return _fade(const BirthDetailsScreen(), settings);
          case AppRoutes.home:
            return _fade(const MainShell(), settings);
          case AppRoutes.cosmicMap:
            return _fade(
              const MainShell(initialTab: AppTab.map),
              settings,
            );
          case AppRoutes.aiGuide:
            if (settings.arguments == 'embedded') {
              return _fade(
                const MainShell(initialTab: AppTab.guide),
                settings,
              );
            }
            return _fade(const AiGuideChatScreen(), settings);
          case AppRoutes.profile:
            return _fade(
              const MainShell(initialTab: AppTab.profile),
              settings,
            );
          case AppRoutes.handScan:
            return _fade(const HandScanScreen(), settings);
          case AppRoutes.palmAnalyzing:
            final palmArgs = settings.arguments is PalmScanArgs
                ? settings.arguments as PalmScanArgs
                : null;
            return _fade(PalmAnalyzingScreen(args: palmArgs), settings);
          case AppRoutes.palmResults:
            return _fade(const PalmReadingResultsScreen(), settings);
          default:
            return _fade(
              AuthGate(firebaseInitError: firebaseInitError),
              settings,
            );
        }
      },
    );
  }

  PageRouteBuilder<dynamic> _fade(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Cubic(0.2, 0, 0, 1),
          ),
          child: child,
        );
      },
    );
  }
}
