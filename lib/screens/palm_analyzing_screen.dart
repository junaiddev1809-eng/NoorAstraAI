import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation/app_routes.dart';
import '../services/api_client.dart';
import '../services/astraveda_api.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/primary_button.dart';
import 'hand_scan_screen.dart';

class PalmAnalyzingScreen extends StatefulWidget {
  const PalmAnalyzingScreen({super.key, this.args});

  final PalmScanArgs? args;

  @override
  State<PalmAnalyzingScreen> createState() => _PalmAnalyzingScreenState();
}

class _PalmAnalyzingScreenState extends State<PalmAnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController glowController;
  bool loading = true;
  String? error;
  Map<String, dynamic>? reading;
  int progress = 18;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _runAnalyze());
  }

  @override
  void dispose() {
    glowController.dispose();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  PalmScanArgs? get args {
    if (widget.args != null) return widget.args;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    return routeArgs is PalmScanArgs ? routeArgs : null;
  }

  Future<void> _runAnalyze() async {
    final scan = args;
    if (scan == null) {
      setState(() {
        loading = false;
        error = 'No palm photo found. Go back and capture your hand again.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
      progress = 28;
    });

    try {
      final ticker = Stream.periodic(const Duration(milliseconds: 450), (i) => i)
          .take(12)
          .listen((_) {
        if (!mounted || !loading) return;
        setState(() => progress = (progress + 5).clamp(0, 92));
      });

      final api = AstraVedaApi();
      final result = await api.analyzePalm(
        imageBytes: scan.imageBytes,
        filename: scan.filename,
        hand: scan.hand,
        tradition: session.tradition,
        profileId: session.profileId,
      );
      await ticker.cancel();

      final readingMap = (result['reading'] is Map<String, dynamic>)
          ? result['reading'] as Map<String, dynamic>
          : result;

      session.lastPalmReading = {
        ...result,
        'reading': readingMap,
        'imageBytes': scan.imageBytes,
      };

      if (!mounted) return;
      setState(() {
        reading = readingMap;
        loading = false;
        progress = 100;
      });

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.palmResults);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.statusCode == 401
            ? 'Sign in again to analyze your palm.'
            : e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final handLabel =
        (args?.hand == 'right') ? 'Analyzing Right Palm' : 'Analyzing Left Palm';

    return Scaffold(
      backgroundColor: AppColors.obsidianCharcoal,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            12,
            AppSpacing.pageMargin,
            24,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _DarkIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkSlate,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.darkSlateBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: error != null
                                ? Colors.redAccent
                                : AppColors.mintSage,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          handLabel,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.cameraText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: glowController,
                      builder: (context, child) {
                        final t = glowController.value;
                        return Container(
                          width: 180 + (t * 12),
                          height: 180 + (t * 12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.mintSage.withValues(alpha: 0.35 + t * 0.2),
                                AppColors.mintSage.withValues(alpha: 0.05),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.back_hand_outlined,
                              size: 64,
                              color: AppColors.cameraText.withValues(alpha: 0.9),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Text(
                      error != null
                          ? 'Analysis paused'
                          : loading
                              ? 'Mapping Palm Geometry'
                              : 'Reading ready',
                      style: AppTypography.titleLg.copyWith(
                        color: AppColors.cameraText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      error ??
                          (loading
                              ? 'Sending your palm photo to AllAstrologyAI vision…'
                              : 'AI palmistry insights are ready.'),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.cameraMuted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress / 100,
                        minHeight: 8,
                        backgroundColor: AppColors.darkSlate,
                        color: AppColors.mintSage,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$progress%',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.cameraText,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const _CheckRow(label: 'Detecting major palm lines'),
                    const SizedBox(height: 12),
                    const _CheckRow(
                      label: 'Cross-referencing with your active tradition',
                    ),
                    const SizedBox(height: 12),
                    const _CheckRow(label: 'Preparing AI insights'),
                  ],
                ),
              ),
              if (error != null) ...[
                PrimaryButton(
                  label: 'Try again',
                  icon: Icons.refresh,
                  backgroundColor: AppColors.mintSage,
                  foregroundColor: AppColors.obsidianCharcoal,
                  onPressed: _runAnalyze,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    'Back to scan',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.cameraMuted,
                    ),
                  ),
                ),
              ] else if (!loading && reading != null)
                PrimaryButton(
                  label: 'View Palm Reading',
                  icon: Icons.arrow_forward,
                  backgroundColor: AppColors.mintSage,
                  foregroundColor: AppColors.obsidianCharcoal,
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      AppRoutes.palmResults,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkIconButton extends StatelessWidget {
  const _DarkIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkSlate,
      shape: CircleBorder(side: BorderSide(color: AppColors.darkSlateBorder)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: AppColors.cameraText, size: 20),
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: AppColors.mintSage, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMd.copyWith(color: AppColors.cameraText),
          ),
        ),
      ],
    );
  }
}
