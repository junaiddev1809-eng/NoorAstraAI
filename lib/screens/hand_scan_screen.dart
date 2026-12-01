import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../navigation/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class PalmScanArgs {
  const PalmScanArgs({
    required this.imageBytes,
    required this.hand,
    this.filename = 'palm.jpg',
  });

  final Uint8List imageBytes;
  final String hand;
  final String filename;
}

class HandScanScreen extends StatefulWidget {
  const HandScanScreen({super.key});

  @override
  State<HandScanScreen> createState() => _HandScanScreenState();
}

class _HandScanScreenState extends State<HandScanScreen>
    with SingleTickerProviderStateMixin {
  bool flashOn = false;
  bool leftHand = true;
  bool tipsOpen = false;
  bool capturing = false;
  int stepIdx = 2;
  final _picker = ImagePicker();

  late final AnimationController scanController;

  static const steps = [
    _ScanStep(
      text: 'Hold your open palm steady inside the frame',
      aligned: false,
      code: 'DETECTING • MOVE SLIGHTLY CLOSER',
    ),
    _ScanStep(
      text: 'Move slightly closer',
      aligned: false,
      code: 'FOCUSING • 74% CLARITY',
    ),
    _ScanStep(
      text: 'Hold your open palm steady inside the frame',
      aligned: true,
      code: 'ALIGNED • 98% CLARITY',
    ),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    scanController.dispose();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  _ScanStep get currentStep => steps[stepIdx];

  Future<void> _capture(ImageSource source) async {
    if (capturing) return;
    setState(() => capturing = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await Navigator.of(context).pushNamed(
        AppRoutes.palmAnalyzing,
        arguments: PalmScanArgs(
          imageBytes: bytes,
          hand: leftHand ? 'left' : 'right',
          filename: file.name.isNotEmpty ? file.name : 'palm.jpg',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open camera/gallery: $e')),
      );
    } finally {
      if (mounted) setState(() => capturing = false);
    }
  }

  Future<void> _showCaptureSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cameraSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Scan your palm',
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.cameraText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Take a clear photo of your open ${leftHand ? 'left' : 'right'} palm.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.cameraMuted,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.photo_camera, color: AppColors.cameraText),
                  title: Text(
                    'Use camera',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.cameraText),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _capture(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: AppColors.cameraText),
                  title: Text(
                    'Choose from gallery',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.cameraText),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _capture(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = currentStep;
    return Scaffold(
      backgroundColor: AppColors.cameraBg,
      body: Stack(
        children: [
          // Simulated camera background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.cameraSurface,
                    AppColors.cameraBg,
                    const Color(0xFF1A1512),
                    AppColors.cameraBg,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [
                    Colors.transparent,
                    AppColors.cameraBg.withValues(alpha: 0.55),
                    AppColors.cameraBg.withValues(alpha: 0.9),
                  ],
                  stops: const [0.35, 0.75, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    8,
                    AppSpacing.pageMargin,
                    8,
                  ),
                  child: Row(
                    children: [
                      _GlassIconButton(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cameraGlass.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.cameraBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: AppColors.emeraldAligned,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'On-device scan • Private',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.cameraText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _GlassIconButton(
                        icon: flashOn ? Icons.flash_on : Icons.flash_off,
                        iconColor: flashOn
                            ? AppColors.emeraldAligned
                            : AppColors.cameraText,
                        onTap: () => setState(() => flashOn = !flashOn),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cameraGlass.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.cameraBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: step.aligned
                                    ? AppColors.emeraldAligned
                                    : AppColors.cameraText,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              step.text,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.cameraText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: 276,
                        height: 336,
                        child: Stack(
                          children: [
                            ..._cornerBrackets(step.aligned),
                            if (step.aligned)
                              AnimatedBuilder(
                                animation: scanController,
                                builder: (context, _) {
                                  final t = scanController.value;
                                  return Positioned(
                                    top: t * 300,
                                    left: 16,
                                    right: 16,
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 2,
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.transparent,
                                                AppColors.emeraldAligned,
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                        Container(
                                          height: 40,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                AppColors.emeraldAligned
                                                    .withValues(alpha: 0.25),
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            Center(
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.diagonal3Values(
                                  leftHand ? 1.0 : -1.0,
                                  1.0,
                                  1.0,
                                ),
                                child: CustomPaint(
                                  size: const Size(220, 280),
                                  painter: _HandOutlinePainter(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        step.code,
                        style: AppTypography.monoSm.copyWith(
                          color: step.aligned
                              ? AppColors.emeraldAligned
                              : AppColors.cameraMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    8,
                    AppSpacing.pageMargin,
                    24,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 224,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.cameraGlass.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.cameraBorder),
                        ),
                        child: Row(
                          children: [
                            _HandToggle(
                              label: 'Left Hand',
                              selected: leftHand,
                              onTap: () => setState(() => leftHand = true),
                            ),
                            _HandToggle(
                              label: 'Right Hand',
                              selected: !leftHand,
                              onTap: () => setState(() => leftHand = false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _PillButton(
                                icon: Icons.center_focus_strong,
                                label: 'Align',
                                muted: true,
                                onTap: () {
                                  setState(() {
                                    stepIdx = (stepIdx + 1) % steps.length;
                                  });
                                },
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: capturing ? null : _showCaptureSheet,
                            child: Container(
                              width: 80,
                              height: 80,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.cameraText,
                                  width: 4,
                                ),
                              ),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: AppColors.cameraText,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  capturing ? Icons.hourglass_top : Icons.back_hand,
                                  color: AppColors.cameraBg,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _PillButton(
                                icon: Icons.lightbulb_outline,
                                label: 'Tips',
                                iconColor: AppColors.emeraldAligned,
                                onTap: () => setState(() => tipsOpen = true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (tipsOpen) _TipsSheet(onClose: () => setState(() => tipsOpen = false)),
        ],
      ),
    );
  }

  List<Widget> _cornerBrackets(bool aligned) {
    final color = aligned ? AppColors.emeraldAligned : AppColors.cameraText;
    Widget corner({
      required Alignment alignment,
      required bool top,
      required bool left,
    }) {
      return Align(
        alignment: alignment,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border(
              top: top ? BorderSide(color: color, width: 2) : BorderSide.none,
              bottom: !top ? BorderSide(color: color, width: 2) : BorderSide.none,
              left: left ? BorderSide(color: color, width: 2) : BorderSide.none,
              right: !left ? BorderSide(color: color, width: 2) : BorderSide.none,
            ),
            borderRadius: BorderRadius.only(
              topLeft: top && left ? const Radius.circular(8) : Radius.zero,
              topRight: top && !left ? const Radius.circular(8) : Radius.zero,
              bottomLeft: !top && left ? const Radius.circular(8) : Radius.zero,
              bottomRight: !top && !left ? const Radius.circular(8) : Radius.zero,
            ),
          ),
        ),
      );
    }

    return [
      corner(alignment: Alignment.topLeft, top: true, left: true),
      corner(alignment: Alignment.topRight, top: true, left: false),
      corner(alignment: Alignment.bottomLeft, top: false, left: true),
      corner(alignment: Alignment.bottomRight, top: false, left: false),
    ];
  }
}

class _ScanStep {
  const _ScanStep({
    required this.text,
    required this.aligned,
    required this.code,
  });

  final String text;
  final bool aligned;
  final String code;
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.cameraText,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cameraGlass.withValues(alpha: 0.75),
      shape: CircleBorder(side: BorderSide(color: AppColors.cameraBorder)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}

class _HandToggle extends StatelessWidget {
  const _HandToggle({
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
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.cameraText : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelMd.copyWith(
              color: selected ? AppColors.cameraBg : AppColors.cameraMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.muted = false,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool muted;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cameraGlass.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.cameraBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: iconColor ??
                  (muted ? AppColors.cameraMuted : AppColors.cameraText),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: muted ? AppColors.cameraMuted : AppColors.cameraText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipsSheet extends StatelessWidget {
  const _TipsSheet({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: Container(
          color: AppColors.cameraBg.withValues(alpha: 0.6),
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
              decoration: const BoxDecoration(
                color: AppColors.cameraSurface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: AppColors.cameraBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.cameraBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'Palm Scanning Tips',
                        style: AppTypography.titleLg.copyWith(
                          color: AppColors.cameraText,
                        ),
                      ),
                      const Spacer(),
                      _GlassIconButton(icon: Icons.close, onTap: onClose),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _TipRow(
                    icon: Icons.wb_sunny_outlined,
                    title: 'Use soft, even lighting',
                    body:
                        'Avoid harsh overhead shadows across your palm creases.',
                  ),
                  const SizedBox(height: 12),
                  const _TipRow(
                    icon: Icons.pan_tool_outlined,
                    title: 'Keep fingers naturally relaxed',
                    body:
                        'Hold your hand flat about 20 cm below the camera lens.',
                  ),
                  const SizedBox(height: 12),
                  const _TipRow(
                    icon: Icons.shield_outlined,
                    title: 'Processed locally on device',
                    body:
                        'Only geometric landmark vectors are saved to your profile.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.emeraldAligned, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.cameraText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.cameraMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HandOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = AppColors.cameraText.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(74, 252)
      ..lineTo(74, 196)
      ..cubicTo(64, 188, 46, 168, 35, 144)
      ..cubicTo(29, 131, 41, 120, 51, 131)
      ..lineTo(69, 152)
      ..lineTo(69, 76)
      ..cubicTo(69, 65, 84, 65, 84, 76)
      ..lineTo(84, 134)
      ..lineTo(92, 134)
      ..lineTo(92, 48)
      ..cubicTo(92, 36, 108, 36, 108, 48)
      ..lineTo(108, 130)
      ..lineTo(116, 130)
      ..lineTo(116, 42)
      ..cubicTo(116, 30, 132, 30, 132, 42)
      ..lineTo(132, 132)
      ..lineTo(140, 132)
      ..lineTo(140, 60)
      ..cubicTo(140, 49, 155, 49, 155, 60)
      ..lineTo(155, 156)
      ..cubicTo(164, 152, 174, 162, 172, 178)
      ..cubicTo(169, 203, 158, 225, 146, 238)
      ..lineTo(146, 252);

    canvas.drawPath(path, outline);

    final line = Paint()
      ..color = AppColors.emeraldAligned
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    _dashedPath(
      canvas,
      Path()
        ..moveTo(84, 168)
        ..cubicTo(102, 162, 126, 164, 146, 154),
      line,
    );
    _dashedPath(
      canvas,
      Path()
        ..moveTo(82, 184)
        ..cubicTo(106, 186, 128, 194, 146, 206),
      line,
    );
    _dashedPath(
      canvas,
      Path()
        ..moveTo(86, 188)
        ..cubicTo(98, 205, 104, 224, 102, 242),
      line,
    );

    final dot = Paint()..color = AppColors.emeraldAligned;
    canvas.drawCircle(const Offset(99, 165), 3, dot);
    canvas.drawCircle(const Offset(122, 189), 3, dot);
    canvas.drawCircle(const Offset(99, 212), 3, dot);
  }

  void _dashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + 3, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 6;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
