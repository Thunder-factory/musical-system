import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/humming_config.dart';
import 'package:flutter_application_1/models/humming.dart';

class HummingProgressCard extends StatelessWidget {
  final HummingJob job;

  const HummingProgressCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final status = job.normalizedStatus;
    final displayProgress = status == HummingStatus.completed
        ? 100
        : job.progress.clamp(0, 100);
    final progress = (displayProgress / 100).toDouble();
    final errorMessage = job.errorMessage?.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor(status)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  HummingConfig.statusMessage(status),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$displayProgress%',
                style: const TextStyle(color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            color: _statusColor(status),
            backgroundColor: const Color(0xFF334155),
          ),
          const SizedBox(height: 8),
          Text(
            status == HummingStatus.failed && errorMessage != null
                ? errorMessage
                : HummingConfig.stageMessage(job.stage),
            style: TextStyle(
              color: status == HummingStatus.failed
                  ? const Color(0xFFF87171)
                  : const Color(0xFF94A3B8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(HummingStatus status) => switch (status) {
        HummingStatus.queued => const Color(0xFFF59E0B),
        HummingStatus.processing => const Color(0xFFD97745),
        HummingStatus.completed => const Color(0xFF4ADE80),
        HummingStatus.failed => const Color(0xFFF87171),
      };

  Color _borderColor(HummingStatus status) =>
      _statusColor(status).withAlpha(89);
}
