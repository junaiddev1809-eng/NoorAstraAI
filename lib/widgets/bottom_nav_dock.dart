import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppTab { home, map, guide, profile }

/// Space reserved under tab content so nothing sits under the floating dock.
const double kBottomNavContentInset = 100;

class BottomNavDock extends StatelessWidget {
  const BottomNavDock({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: 88 + bottomSafe,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Opaque fade so chat/composer never shows through the dock
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.surface.withValues(alpha: 0),
                      AppColors.surface.withValues(alpha: 0.85),
                      AppColors.surface,
                    ],
                    stops: const [0.0, 0.4, 0.75],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: Material(
                  color: AppColors.surfaceCard,
                  elevation: 6,
                  shadowColor: AppColors.onSurface.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.outline),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        _NavItem(
                          icon: Icons.home_rounded,
                          label: 'Home',
                          selected: current == AppTab.home,
                          onTap: () => onSelect(AppTab.home),
                        ),
                        _NavItem(
                          icon: Icons.explore_outlined,
                          label: 'My Map',
                          selected: current == AppTab.map,
                          onTap: () => onSelect(AppTab.map),
                        ),
                        _NavItem(
                          icon: Icons.forum_outlined,
                          label: 'AI Guide',
                          selected: current == AppTab.guide,
                          onTap: () => onSelect(AppTab.guide),
                        ),
                        _NavItem(
                          icon: Icons.person_outline,
                          label: 'Profile',
                          selected: current == AppTab.profile,
                          onTap: () => onSelect(AppTab.profile),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.onSurfaceMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 2),
              Text(label, style: AppTypography.labelSm.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
