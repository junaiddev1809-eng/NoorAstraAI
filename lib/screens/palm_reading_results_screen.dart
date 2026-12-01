import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation/app_routes.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class PalmReadingResultsScreen extends StatefulWidget {
  const PalmReadingResultsScreen({super.key});

  @override
  State<PalmReadingResultsScreen> createState() =>
      _PalmReadingResultsScreenState();
}

class _PalmReadingResultsScreenState extends State<PalmReadingResultsScreen> {
  bool isLeftHand = true;
  String filter = 'all';

  static const _fallbackReadings = [
    _LineReading(
      id: 'life',
      title: 'Life Line (Jeevan Rekha)',
      badge: 'Strong Arc',
      color: AppColors.mintSage,
      body:
          'Your wide, sweeping curve around the Venus mount reflects steady vitality and a natural ability to recover quickly after busy seasons.',
    ),
    _LineReading(
      id: 'head',
      title: 'Head Line (Mastishka Rekha)',
      badge: 'Gentle Slope',
      color: AppColors.warmCopper,
      body:
          'A clear line sloping gently toward the Moon mount signals practical problem-solving balanced by creative imagination.',
    ),
    _LineReading(
      id: 'heart',
      title: 'Heart Line (Hridaya Rekha)',
      badge: 'Warm & Clear',
      color: AppColors.mintSage,
      body:
          'Rising smoothly toward the Jupiter mount, your heart line points to loyal, sincere connections and clear emotional boundaries.',
    ),
    _LineReading(
      id: 'fate',
      title: 'Fate Line (Bhagya Rekha)',
      badge: 'Self-Directed',
      color: AppColors.warmCopper,
      body:
          'An ascending line strengthening near mid-palm indicates self-made momentum and meaningful career pivots driven by personal purpose.',
    ),
  ];

  Map<String, dynamic>? get _reading {
    final stored = session.lastPalmReading;
    if (stored == null) return null;
    final nested = stored['reading'];
    if (nested is Map<String, dynamic>) return nested;
    return stored;
  }

  List<_LineReading> get readings {
    final lines = _reading?['lines'];
    if (lines is! List || lines.isEmpty) return _fallbackReadings;
    return lines.map((raw) {
      final m = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      final id = (m['id'] ?? 'life').toString();
      final colorKey = (m['colorKey'] ?? '').toString();
      return _LineReading(
        id: id,
        title: (m['title'] ?? id).toString(),
        badge: (m['badge'] ?? 'Insight').toString(),
        color: colorKey == 'copper' ? AppColors.warmCopper : AppColors.mintSage,
        body: (m['body'] ?? '').toString(),
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    final hand = (_reading?['hand'] ?? '').toString().toLowerCase();
    isLeftHand = hand != 'right';
  }

  static const filters = [
    ('all', 'Overview'),
    ('life', 'Life Line'),
    ('head', 'Head Line'),
    ('heart', 'Heart Line'),
    ('fate', 'Fate Line'),
  ];

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = readings
        .where((r) => filter == 'all' || r.id == filter)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.obsidianCharcoal,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                12,
                AppSpacing.pageMargin,
                12,
              ),
              decoration: BoxDecoration(
                color: AppColors.obsidianCharcoal.withValues(alpha: 0.9),
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.darkSlateBorder.withValues(alpha: 0.6),
                  ),
                ),
              ),
              child: Row(
                children: [
                  _DarkCircleBtn(
                    icon: Icons.arrow_back,
                    onTap: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.handScan,
                        (route) => route.isFirst || route.settings.name == AppRoutes.home,
                      );
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Your Palm Reading',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleLg.copyWith(
                        color: AppColors.cameraText,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => isLeftHand = !isLeftHand),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkSlate,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.darkSlateBorder),
                      ),
                      child: Text(
                        '${isLeftHand ? 'Left Hand' : 'Right Hand'} ▾',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.cameraText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                16,
                AppSpacing.pageMargin,
                120,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkSlate,
                    borderRadius: BorderRadius.circular(AppRadii.xxl),
                    border: Border.all(color: AppColors.darkSlateBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 112,
                            height: 144,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF3A2A22),
                                          Color(0xFF1B1D1A),
                                        ],
                                      ),
                                    ),
                                  ),
                                  CustomPaint(
                                    painter: _OverlayPainter(filter: filter),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSage
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.mintSage
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    (_reading?['traditionSyncLabel'] ??
                                            'Synced with Vedic Hast Rekha')
                                        .toString(),
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.mintSage,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  (_reading?['summaryTitle'] ??
                                          'Balanced Earth & Air')
                                      .toString(),
                                  style: AppTypography.titleLg.copyWith(
                                    color: AppColors.cameraText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  (_reading?['summaryBody'] ??
                                          'Deep, unbroken primary lines show steady resilience paired with expressive intuition.')
                                      .toString(),
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.cameraMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: filters.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final f = filters[index];
                            final selected = filter == f.$1;
                            return GestureDetector(
                              onTap: () => setState(() => filter = f.$1),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.mintSage
                                      : AppColors.obsidianCharcoal,
                                  borderRadius: BorderRadius.circular(999),
                                  border: selected
                                      ? null
                                      : Border.all(
                                          color: AppColors.darkSlateBorder,
                                        ),
                                ),
                                child: Text(
                                  f.$2,
                                  style: AppTypography.labelMd.copyWith(
                                    color: selected
                                        ? AppColors.obsidianCharcoal
                                        : AppColors.cameraMuted,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...visible.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ReadingCard(reading: r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            12,
            AppSpacing.pageMargin,
            12,
          ),
          decoration: const BoxDecoration(
            color: AppColors.obsidianCharcoal,
            border: Border(top: BorderSide(color: AppColors.darkSlateBorder)),
          ),
          child: Row(
            children: [
              Material(
                color: AppColors.darkSlate,
                shape: StadiumBorder(
                  side: BorderSide(color: AppColors.darkSlateBorder),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.handScan);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Text(
                      'Scan Right Hand',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.cameraText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Material(
                  color: AppColors.mintSage,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.aiGuide);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Discuss with AI Guide',
                        textAlign: TextAlign.center,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.obsidianCharcoal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineReading {
  const _LineReading({
    required this.id,
    required this.title,
    required this.badge,
    required this.color,
    required this.body,
  });

  final String id;
  final String title;
  final String badge;
  final Color color;
  final String body;
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({required this.reading});

  final _LineReading reading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: reading.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reading.title,
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.cameraText,
                  ),
                ),
              ),
              Text(
                reading.badge,
                style: AppTypography.monoSm.copyWith(color: reading.color),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reading.body,
            style: AppTypography.bodyMd.copyWith(color: AppColors.cameraMuted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: AppColors.mintSage,
              ),
              const SizedBox(width: 4),
              Text(
                'Synced with Vedic Hast Rekha',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.mintSage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkCircleBtn extends StatelessWidget {
  const _DarkCircleBtn({required this.icon, required this.onTap});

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
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: AppColors.cameraText),
        ),
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter({required this.filter});

  final String filter;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 120;
    final sy = size.height / 150;

    void drawLine(Path Function() builder, Color color, String id,
        {bool dashed = false}) {
      final opacity = (filter == 'all' || filter == id) ? 1.0 : 0.2;
      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = dashed ? 2 : 2.5
        ..strokeCap = StrokeCap.round;
      final path = builder().transform(
        Matrix4.diagonal3Values(sx, sy, 1).storage,
      );
      if (!dashed) {
        canvas.drawPath(path, paint);
        return;
      }
      for (final metric in path.computeMetrics()) {
        var d = 0.0;
        while (d < metric.length) {
          final next = (d + 3).clamp(0, metric.length).toDouble();
          canvas.drawPath(metric.extractPath(d, next), paint);
          d += 6;
        }
      }
    }

    drawLine(
      () => Path()
        ..moveTo(34, 74)
        ..cubicTo(49, 70, 68, 71, 86, 62),
      AppColors.mintSage,
      'heart',
    );
    drawLine(
      () => Path()
        ..moveTo(35, 85)
        ..cubicTo(51, 86, 69, 91, 85, 98),
      AppColors.warmCopper,
      'head',
    );
    drawLine(
      () => Path()
        ..moveTo(37, 87)
        ..cubicTo(49, 97, 54, 111, 51, 127),
      AppColors.mintSage,
      'life',
    );
    drawLine(
      () => Path()
        ..moveTo(62, 125)
        ..cubicTo(62, 107, 61, 91, 63, 69),
      AppColors.warmCopper,
      'fate',
      dashed: true,
    );
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter oldDelegate) =>
      oldDelegate.filter != filter;
}
