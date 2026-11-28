import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/humming_config.dart';
import 'package:flutter_application_1/models/humming.dart';

class HummingHistoryItem extends StatelessWidget {
  final HummingJob job;
  final bool selected;
  final ValueChanged<HummingJob>? onOpenResult;
  final Future<void> Function(HummingJob job, HummingVersion version)? onPlay;
  final String? activeTrackId;
  final bool isPlaying;
  final bool isLoading;

  const HummingHistoryItem({
    super.key,
    required this.job,
    this.selected = false,
    this.onOpenResult,
    this.onPlay,
    this.activeTrackId,
    this.isPlaying = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final status = job.normalizedStatus;
    final title = job.title.trim().isEmpty ? 'Tarareo' : job.title;
    final hasResults =
        status == HummingStatus.completed && job.versions.isNotEmpty;
    final progress = (job.progress.clamp(0, 100) / 100).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF182A3D) : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? const Color(0xFFD97745) : const Color(0xFF334155),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.graphic_eq, size: 18, color: _statusColor(status)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                status.label,
                style: TextStyle(color: _statusColor(status), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDate(job.createdAt),
                  style:
                      const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ),
              if (hasResults && onOpenResult != null)
                TextButton(
                  onPressed: () => onOpenResult!(job),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFD97745),
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Ver resultado'),
                ),
              if (hasResults && onPlay != null)
                ...job.versions.take(3).map(
                      (version) => IconButton(
                        onPressed: () => onPlay!(job, version),
                        tooltip: _trackIsPlaying(version)
                            ? 'Pausar'
                            : 'Reproducir versión ${version.number}',
                        icon: _trackIsLoading(version)
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                _trackIsPlaying(version)
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill,
                              ),
                        color: const Color(0xFFD97745),
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints.tightFor(
                          width: 30,
                          height: 30,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
            ],
          ),
          if (job.isActive) ...[
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              color: const Color(0xFFD97745),
              backgroundColor: const Color(0xFF334155),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Fecha no disponible';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  Color _statusColor(HummingStatus status) => switch (status) {
        HummingStatus.queued => const Color(0xFFF59E0B),
        HummingStatus.processing => const Color(0xFFD97745),
        HummingStatus.completed => const Color(0xFF4ADE80),
        HummingStatus.failed => const Color(0xFFF87171),
      };

  bool _trackIsActive(HummingVersion version) =>
      activeTrackId == 'humming:${job.id}:${version.number}' ||
      (job.songId != null &&
          job.chosenVersion == version.number &&
          activeTrackId == job.songId);

  bool _trackIsPlaying(HummingVersion version) =>
      _trackIsActive(version) && isPlaying;

  bool _trackIsLoading(HummingVersion version) =>
      _trackIsActive(version) && isLoading;
}
