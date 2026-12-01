import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_chip.dart';
import '../widgets/icon_circle_button.dart';
import '../widgets/primary_button.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    this.onOpenMap,
    this.onOpenGuide,
    this.onOpenProfile,
  });

  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenGuide;
  final VoidCallback? onOpenProfile;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  static const traditions = [
    'Hindu / Vedic',
    'Western Astrology',
    'Islamic / Lunar & Abjad',
    'Chinese / BaZi',
  ];

  String _displayName() {
    final fromAuth = AuthService.instance.currentUser?.displayName;
    if (fromAuth != null && fromAuth.trim().isNotEmpty) {
      return fromAuth.trim().split(' ').first;
    }
    if (session.fullName.trim().isNotEmpty) {
      return session.fullName.trim().split(' ').first;
    }
    return 'Seeker';
  }

  String get _traditionLabel {
    final t = session.tradition;
    if (traditions.contains(t)) return t;
    if (t.startsWith('Islamic')) return traditions[2];
    return traditions[0];
  }

  Future<void> _pickTradition() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text('Your tradition', style: AppTypography.titleMd),
              ),
              ...traditions.map((t) {
                final active = t == _traditionLabel;
                return ListTile(
                  title: Text(t, style: AppTypography.bodyMd),
                  trailing: active
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, t),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    await session.setTradition(selected);
    setState(() {});
  }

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sunday, Nov 29',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Good morning, ${_displayName()}',
                        style: AppTypography.headlineMd,
                      ),
                    ],
                  ),
                ),
                GlassChip(
                  label: '$_traditionLabel ▾',
                  icon: Icons.auto_awesome,
                  onTap: _pickTradition,
                ),
                const SizedBox(width: 8),
                IconCircleButton(
                  icon: Icons.logout,
                  tooltip: 'Sign out',
                  onPressed: () async {
                    session.resetMemory();
                    await AuthService.instance.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.auth,
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.xxl),
                border: Border.all(color: AppColors.outline),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.surfaceCard,
                    AppColors.primaryTint,
                    AppColors.secondaryTint,
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.ambientShadow,
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "TODAY'S GUIDANCE",
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Rohini • Waxing',
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Clarity arrives through quiet observation',
                    style: AppTypography.headlineLg,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'With the Moon harmonizing your fourth house, step back from urgent decisions and anchor your creative priorities before midday.',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SecondaryButton(
                    label: 'Read Full Insight',
                    onPressed: () {
                      if (widget.onOpenGuide != null) {
                        widget.onOpenGuide!();
                      } else {
                        Navigator.of(context).pushNamed(AppRoutes.aiGuide);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: AppSpacing.gutterMd,
              mainAxisSpacing: AppSpacing.gutterMd,
              childAspectRatio: 1.05,
              children: [
                _FeatureTile(
                  icon: Icons.explore_outlined,
                  iconBg: AppColors.primaryTint,
                  iconColor: AppColors.primary,
                  title: 'My Cosmic Map',
                  subtitle: 'Natal & transit chart',
                  onTap: () {
                    if (widget.onOpenMap != null) {
                      widget.onOpenMap!();
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.cosmicMap);
                    }
                  },
                ),
                _FeatureTile(
                  icon: Icons.forum_outlined,
                  iconBg: AppColors.secondaryTint,
                  iconColor: AppColors.secondary,
                  title: 'Ask AI Guide',
                  subtitle: 'Personal dialogue',
                  onTap: () {
                    if (widget.onOpenGuide != null) {
                      widget.onOpenGuide!();
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.aiGuide);
                    }
                  },
                ),
                _FeatureTile(
                  icon: Icons.diversity_1_outlined,
                  iconBg: AppColors.secondaryTint,
                  iconColor: AppColors.secondary,
                  title: 'Compatibility',
                  subtitle: 'Synastry & bonds',
                  onTap: () {
                    if (widget.onOpenGuide != null) {
                      widget.onOpenGuide!();
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.aiGuide);
                    }
                  },
                ),
                _FeatureTile(
                  icon: Icons.dark_mode_outlined,
                  iconBg: AppColors.primaryTint,
                  iconColor: AppColors.primary,
                  title: 'Daily Phases',
                  subtitle: 'Lunar & solar hours',
                  onTap: () {
                    if (widget.onOpenMap != null) {
                      widget.onOpenMap!();
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.cosmicMap);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Palm scan entry — feature exists in HTML set, linked for discoverability
            Material(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.xxl),
              child: InkWell(
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.handScan),
                borderRadius: BorderRadius.circular(AppRadii.xxl),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.xxl),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryTint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.back_hand_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AI Palm Scan', style: AppTypography.titleMd),
                            Text(
                              'On-device hand reading',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(AppRadii.xxl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xxl),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const Spacer(),
              Text(title, style: AppTypography.titleMd),
              const SizedBox(height: 4),
              Text(
                subtitle,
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
