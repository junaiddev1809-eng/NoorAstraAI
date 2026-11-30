import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_chip.dart';

class CosmicMapScreen extends StatefulWidget {
  const CosmicMapScreen({super.key});

  @override
  State<CosmicMapScreen> createState() => _CosmicMapScreenState();
}

class _CosmicMapScreenState extends State<CosmicMapScreen> {
  static const traditions = [
    'Hindu / Vedic',
    'Western Astrology',
    'Islamic / Lunar',
    'Chinese / BaZi',
  ];
  int traditionIndex = 0;
  bool showVisual = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            16,
            AppSpacing.pageMargin,
            120,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Cosmic Map', style: AppTypography.headlineMd),
                ),
                GlassChip(
                  label: '${traditions[traditionIndex]} ▾',
                  icon: Icons.auto_awesome,
                  onTap: () {
                    setState(() {
                      traditionIndex =
                          (traditionIndex + 1) % traditions.length;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  _Segment(
                    label: 'Visual Map',
                    selected: showVisual,
                    onTap: () => setState(() => showVisual = true),
                  ),
                  _Segment(
                    label: 'Data Breakdown',
                    selected: !showVisual,
                    onTap: () => setState(() => showVisual = false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (showVisual) const _VisualMapCard() else const _DataBreakdownCard(),
            const SizedBox(height: 20),
            const Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Primary Alignment',
                    title: 'Taurus',
                    mono: 'Rohini',
                    monoColor: AppColors.primary,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _MetricCard(
                    label: 'Lunar Phase',
                    title: 'Waxing',
                    mono: '74% Illum.',
                    monoColor: AppColors.secondaryText,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _MetricCard(
                    label: 'Current Life Cycle',
                    title: 'Venus',
                    mono: 'Year 4 / 20',
                    monoColor: AppColors.onSurfaceMuted,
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

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceCard : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: AppColors.ambientShadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelMd.copyWith(
              color: selected ? AppColors.onSurface : AppColors.onSurfaceMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _VisualMapCard extends StatelessWidget {
  const _VisualMapCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Natal & Transit Wheel',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const Spacer(),
              Text(
                "23°14' Taurus",
                style: AppTypography.monoSm.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 260,
            height: 260,
            child: CustomPaint(painter: _ChartWheelPainter()),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.outline, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.primary, label: 'Trine Aspects'),
              const SizedBox(width: 20),
              _Legend(color: AppColors.secondary, label: 'Lunar Nodes'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DataBreakdownCard extends StatelessWidget {
  const _DataBreakdownCard();

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Lagna (Ascendant)', "Taurus 23°14'", AppColors.primary),
      ('Chandra (Moon)', "Rohini 14°08'", AppColors.secondaryText),
      ('Surya (Sun)', "Aries 29°41'", AppColors.onSurfaceMuted),
      ('Shukra (Venus)', "Gemini 06°52'", AppColors.onSurfaceMuted),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Planetary Positions', style: AppTypography.titleMd),
              const Spacer(),
              Text(
                'Lahiri Ayanamsa',
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.outline),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(r.$1, style: AppTypography.bodyMd),
                  ),
                  Text(
                    r.$2,
                    style: AppTypography.monoSm.copyWith(color: r.$3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.title,
    required this.mono,
    required this.monoColor,
  });

  final String label;
  final String title;
  final String mono;
  final Color monoColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(title, style: AppTypography.titleMd),
          const SizedBox(height: 2),
          Text(mono, style: AppTypography.monoSm.copyWith(color: monoColor)),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _ChartWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final indigo = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final indigoSolid = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final coral = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(c, 126, indigo);
    canvas.drawCircle(c, 106, indigoSolid);
    coral.strokeWidth = 1.1;
    // dashed inner
    _drawDashedCircle(canvas, c, 64, coral);
    canvas.drawCircle(c, 24, indigoSolid);

    final spoke = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..strokeWidth = 0.9;
    canvas.drawLine(Offset(c.dx, 14), Offset(c.dx, size.height - 14), spoke);
    canvas.drawLine(Offset(14, c.dy), Offset(size.width - 14, c.dy), spoke);
    canvas.drawLine(const Offset(51, 51), Offset(size.width - 51, size.height - 51), spoke);
    canvas.drawLine(Offset(size.width - 51, 51), Offset(51, size.height - 51), spoke);

    final triIndigo = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round;
    final triCoral = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      Path()
        ..moveTo(140, 34)
        ..lineTo(232, 193)
        ..lineTo(48, 193)
        ..close(),
      triIndigo,
    );
    canvas.drawPath(
      Path()
        ..moveTo(140, 246)
        ..lineTo(48, 87)
        ..lineTo(232, 87)
        ..close(),
      triCoral,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(0.785398);
    canvas.drawRect(
      const Rect.fromLTWH(-64, -64, 128, 128),
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.restore();

    // nodes
    canvas.drawCircle(const Offset(140, 34), 5, Paint()..color = AppColors.primary);
    canvas.drawCircle(const Offset(232, 193), 4.5, Paint()..color = AppColors.secondary);
    canvas.drawCircle(
      const Offset(48, 193),
      4.5,
      Paint()
        ..color = AppColors.pureWhite
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      const Offset(48, 193),
      4.5,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(const Offset(140, 246), 4.5, Paint()..color = AppColors.secondary);
    canvas.drawCircle(c, 3.5, Paint()..color = AppColors.primary);
  }

  void _drawDashedCircle(Canvas canvas, Offset c, double r, Paint paint) {
    const dash = 3.0;
    const gap = 4.0;
    final circ = 2 * 3.14159 * r;
    final n = (circ / (dash + gap)).floor();
    for (var i = 0; i < n; i++) {
      final a1 = (i * (dash + gap)) / r;
      final a2 = a1 + dash / r;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a1,
        a2 - a1,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
