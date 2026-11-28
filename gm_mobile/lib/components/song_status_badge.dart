import 'package:flutter/material.dart';

class SongStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const SongStatusBadge({
    super.key,
    required this.label,
    this.color = const Color(0xFFD97745),
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .45)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      );
}
