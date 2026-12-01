import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/astra_brand_mark.dart';
import '../widgets/primary_button.dart';

class TraditionOnboardingScreen extends StatefulWidget {
  const TraditionOnboardingScreen({super.key});

  @override
  State<TraditionOnboardingScreen> createState() =>
      _TraditionOnboardingScreenState();
}

class _TraditionOnboardingScreenState extends State<TraditionOnboardingScreen> {
  int selectedIndex = 0;

  static const traditions = [
    _Tradition(
      title: 'Hindu / Vedic',
      subtitle: 'Jyotish & Nakshatra',
      painter: _YantraPainter(),
    ),
    _Tradition(
      title: 'Western Astrology',
      subtitle: 'Tropical & Houses',
      painter: _CelestialPainter(),
    ),
    _Tradition(
      title: 'Islamic / Lunar & Abjad',
      subtitle: 'Manazil & Hijri',
      painter: _CrescentPainter(),
    ),
    _Tradition(
      title: 'Chinese / BaZi',
      subtitle: 'Four Pillars & Qi',
      painter: _YinYangPainter(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            24,
            AppSpacing.pageMargin,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Expanded(child: AstraBrandMark(logoSize: 40, compact: true)),
                  SizedBox(width: 8),
                  _StepIndicator(activeStep: 0),
                ],
              ),
              const SizedBox(height: 32),
              Text('Choose Your Tradition', style: AppTypography.displayLgMobile),
              const SizedBox(height: 10),
              Text(
                'Your charts, calendar, and AI guide adapt automatically',
                style: AppTypography.bodyLg.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: traditions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.gutterMd,
                    mainAxisSpacing: AppSpacing.gutterMd,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final item = traditions[index];
                    final selected = selectedIndex == index;
                    return _TraditionCard(
                      tradition: item,
                      selected: selected,
                      onTap: () => setState(() => selectedIndex = index),
                    );
                  },
                ),
              ),
              PrimaryButton(
                label: 'Continue',
                onPressed: () async {
                  await session.setTradition(traditions[selectedIndex].title);
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamed(AppRoutes.birthDetails);
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Asked once — change anytime from the home screen chip',
                textAlign: TextAlign.center,
                style: AppTypography.labelMd.copyWith(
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

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(active: activeStep == 0, wide: true),
        const SizedBox(width: 6),
        _Dot(active: activeStep == 1, wide: activeStep == 1),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, this.wide = false});

  final bool active;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 6,
      width: wide ? 24 : 8,
      decoration: BoxDecoration(
        color: active
            ? AppColors.primary
            : (wide ? AppColors.primary.withValues(alpha: 0.3) : AppColors.outlineStrong),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _Tradition {
  const _Tradition({
    required this.title,
    required this.subtitle,
    required this.painter,
  });

  final String title;
  final String subtitle;
  final CustomPainter painter;
}

class _TraditionCard extends StatelessWidget {
  const _TraditionCard({
    required this.tradition,
    required this.selected,
    required this.onTap,
  });

  final _Tradition tradition;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryTint : AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(AppRadii.xxl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xxl),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outline,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.surfaceCard
                          : AppColors.surfaceMuted,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.outline,
                      ),
                    ),
                    child: CustomPaint(
                      painter: tradition.painter,
                      child: const SizedBox.expand(),
                    ),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(tradition.title, style: AppTypography.titleMd),
              const SizedBox(height: 4),
              Text(
                tradition.subtitle,
                style: AppTypography.bodyMd.copyWith(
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

class _YantraPainter extends CustomPainter {
  const _YantraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 12, paint);
    final path1 = Path()
      ..moveTo(c.dx, c.dy - 12)
      ..lineTo(c.dx + 10.4, c.dy + 6)
      ..lineTo(c.dx - 10.4, c.dy + 6)
      ..close();
    final path2 = Path()
      ..moveTo(c.dx, c.dy + 12)
      ..lineTo(c.dx - 10.4, c.dy - 6)
      ..lineTo(c.dx + 10.4, c.dy - 6)
      ..close();
    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
    canvas.drawCircle(c, 2.2, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CelestialPainter extends CustomPainter {
  const _CelestialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 7, paint);
    canvas.drawCircle(c, 13, paint);
    // Cardinal rays
    canvas.drawLine(Offset(c.dx, c.dy - 18), Offset(c.dx, c.dy - 15), paint);
    canvas.drawLine(Offset(c.dx, c.dy + 15), Offset(c.dx, c.dy + 18), paint);
    canvas.drawLine(Offset(c.dx - 18, c.dy), Offset(c.dx - 15, c.dy), paint);
    canvas.drawLine(Offset(c.dx + 15, c.dy), Offset(c.dx + 18, c.dy), paint);
    // Diagonal rays
    const d = 0.7071;
    canvas.drawLine(
      Offset(c.dx - 14 * d, c.dy - 14 * d),
      Offset(c.dx - 18 * d, c.dy - 18 * d),
      paint,
    );
    canvas.drawLine(
      Offset(c.dx + 14 * d, c.dy - 14 * d),
      Offset(c.dx + 18 * d, c.dy - 18 * d),
      paint,
    );
    canvas.drawLine(
      Offset(c.dx - 14 * d, c.dy + 14 * d),
      Offset(c.dx - 18 * d, c.dy + 18 * d),
      paint,
    );
    canvas.drawLine(
      Offset(c.dx + 14 * d, c.dy + 14 * d),
      Offset(c.dx + 18 * d, c.dy + 18 * d),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CrescentPainter extends CustomPainter {
  const _CrescentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2 - 2, size.height / 2 + 1);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 11),
      -0.8,
      4.2,
      false,
      paint,
    );
    // star
    final star = Offset(c.dx + 8, c.dy - 8);
    canvas.drawCircle(star, 1.5, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _YinYangPainter extends CustomPainter {
  const _YinYangPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 13, paint);
    final path = Path()
      ..moveTo(c.dx, c.dy - 13)
      ..arcToPoint(Offset(c.dx, c.dy), radius: const Radius.circular(6.5), clockwise: false)
      ..arcToPoint(Offset(c.dx, c.dy + 13), radius: const Radius.circular(6.5));
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(c.dx, c.dy - 6.5), 1.5, paint..style = PaintingStyle.fill);
    canvas.drawCircle(
      Offset(c.dx, c.dy + 6.5),
      1.5,
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
