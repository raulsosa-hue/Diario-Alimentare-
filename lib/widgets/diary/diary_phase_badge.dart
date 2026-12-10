import 'package:flutter/material.dart';

import '../../styles.dart';

/// The same compact badge in event cards and the weekly summary.
class DiaryPhaseBadge extends StatelessWidget {
  const DiaryPhaseBadge({super.key, required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.24), width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DS.bodyText.copyWith(
          fontSize: 11.2,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.45,
          color: accent.withValues(alpha: 0.90),
        ),
      ),
    );
  }
}
