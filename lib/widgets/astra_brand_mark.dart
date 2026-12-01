import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// AllAstrologyAI logo + wordmark used on auth and loading surfaces.
class AstraBrandMark extends StatelessWidget {
  const AstraBrandMark({super.key, this.logoSize = 56, this.compact = false});

  final double logoSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/branding/app_icon.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => SizedBox(
              width: logoSize,
              height: logoSize,
              child: const ColoredBox(color: Colors.black),
            ),
          ),
        ),
        SizedBox(width: compact ? 8 : 12),
        Text(
          'AllAstrologyAI',
          style: compact ? AppTypography.titleMd : AppTypography.titleLg,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
