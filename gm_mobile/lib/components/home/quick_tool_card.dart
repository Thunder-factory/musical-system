import 'package:flutter/material.dart';

class QuickToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool available;

  const QuickToolCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.available = true,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = available ? Colors.white : const Color(0xFF64748B);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF243244)),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: available ? const Color(0xFFD97745) : foreground,
                size: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Color(0xFF94A3B8), fontSize: 11)),
                ],
              ),
            ),
            if (!available)
              const Icon(Icons.lock_outline,
                  color: Color(0xFF64748B), size: 16),
          ],
        ),
      ),
    );
  }
}
