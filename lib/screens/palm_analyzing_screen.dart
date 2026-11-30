import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/primary_button.dart';

class PalmAnalyzingScreen extends StatefulWidget {
  const PalmAnalyzingScreen({super.key});

  @override
  State<PalmAnalyzingScreen> createState() => _PalmAnalyzingScreenState();
}

class _PalmAnalyzingScreenState extends State<PalmAnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController glowController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    glowController.dispose();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                          decoration: const BoxDecoration(
                            color: AppColors.mintSage,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Analyzing Left Palm',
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
                        return Opacity(
                          opacity: 0.75 + (glowController.value * 0.25),
                          child: child,
                        );
                      },
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          decoration: BoxDecoration(
                            color: AppColors.darkSlate,
                            borderRadius: BorderRadius.circular(AppRadii.xxl),
                            border: Border.all(color: AppColors.darkSlateBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Simulated palm photo
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFF3A2A22),
                                      const Color(0xFF2A1E18),
                                      AppColors.darkSlate,
                                    ],
                                  ),
                                ),
                              ),
                              CustomPaint(painter: _PalmTracePainter()),
                              // edge scrim
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.obsidianCharcoal
                                          .withValues(alpha: 0.4),
                                      Colors.transparent,
                                      AppColors.obsidianCharcoal
                                          .withValues(alpha: 0.8),
                                    ],
                                    stops: const [0, 0.45, 1],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.obsidianCharcoal
                                        .withValues(alpha: 0.75),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md),
                                    border: Border.all(
                                      color: AppColors.darkSlateBorder,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      _LegendDot(
                                        color: AppColors.mintSage,
                                        label: 'Heart & Life',
                                      ),
                                      const SizedBox(width: 12),
                                      _LegendDot(
                                        color: AppColors.warmCopper,
                                        label: 'Head & Fate',
                                      ),
                                      const Spacer(),
                                      Text(
                                        '4 LINES',
                                        style: AppTypography.monoSm.copyWith(
                                          color: AppColors.mintSage,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.darkSlate,
                        borderRadius: BorderRadius.circular(AppRadii.xxl),
                        border: Border.all(color: AppColors.darkSlateBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Mapping Palm Geometry',
                                style: AppTypography.titleMd.copyWith(
                                  color: AppColors.cameraText,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '85%',
                                style: AppTypography.monoSm.copyWith(
                                  color: AppColors.mintSage,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: const LinearProgressIndicator(
                              value: 0.85,
                              minHeight: 8,
                              backgroundColor: AppColors.darkSlateBorder,
                              valueColor: AlwaysStoppedAnimation(
                                AppColors.mintSage,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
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
                  ],
                ),
              ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(color: AppColors.cameraText),
        ),
      ],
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

class _PalmTracePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 300;
    final sy = size.height / 400;

    Path scale(Path p) {
      final m = Matrix4.diagonal3Values(sx, sy, 1);
      return p.transform(m.storage);
    }

    final mint = Paint()
      ..color = AppColors.mintSage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    final copper = Paint()
      ..color = AppColors.warmCopper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    // Heart
    canvas.drawPath(
      scale(
        Path()
          ..moveTo(84, 198)
          ..cubicTo(122, 186, 168, 188, 214, 166),
      ),
      mint,
    );
    // Head
    canvas.drawPath(
      scale(
        Path()
          ..moveTo(86, 226)
          ..cubicTo(128, 228, 172, 242, 212, 260),
      ),
      copper,
    );
    // Life
    canvas.drawPath(
      scale(
        Path()
          ..moveTo(92, 230)
          ..cubicTo(122, 256, 134, 294, 128, 338),
      ),
      mint,
    );
    // Fate dashed
    final fatePaint = Paint()
      ..color = AppColors.warmCopper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    final fate = scale(
      Path()
        ..moveTo(156, 334)
        ..cubicTo(156, 286, 154, 242, 158, 184),
    );
    for (final metric in fate.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final next = (d + 5).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(d, next), fatePaint);
        d += 9;
      }
    }

    void dot(double x, double y, Color c, [double r = 4]) {
      canvas.drawCircle(Offset(x * sx, y * sy), r, Paint()..color = c);
    }

    dot(84, 198, AppColors.mintSage);
    dot(214, 166, AppColors.mintSage);
    dot(86, 226, AppColors.warmCopper);
    dot(212, 260, AppColors.warmCopper);
    dot(128, 338, AppColors.mintSage);
    dot(158, 184, AppColors.warmCopper, 3.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
