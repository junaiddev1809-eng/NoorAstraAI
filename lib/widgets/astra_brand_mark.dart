import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// NoorAstra AI logo + wordmark used on auth and loading surfaces.
class AstraBrandMark extends StatelessWidget {
  const AstraBrandMark({super.key, this.logoSize = 56});

  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/branding/app_icon.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            'NoorAstra AI',
            style: AppTypography.titleLg,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
