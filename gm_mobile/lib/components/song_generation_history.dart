import 'package:flutter/material.dart';

import 'package:flutter_application_1/models/song_generation.dart';

class SongGenerationHistory extends StatelessWidget {
  final List<SongGenerationJob> jobs;
  final bool loading;
  final String? error;
  final Future<void> Function()? onRefresh;
  final Future<void> Function(String songId, String title)? onPlay;

  const SongGenerationHistory({
    super.key,
    required this.jobs,
    this.loading = false,
    this.error,
    this.onRefresh,
    this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: Color(0xFFD97745)),
        ),
      );
    }

    if (error != null) {
      return _message(
        icon: Icons.error_outline,
        text: error!,
        action: onRefresh == null
            ? null
            : TextButton(onPressed: onRefresh, child: const Text('Reintentar')),
      );
    }

    if (jobs.isEmpty) {
      return _message(
        icon: Icons.history,
        text: 'Todavía no tienes generaciones anteriores.',
      );
    }

    return Column(
      children: jobs.map((job) => _jobCard(job)).toList(),
    );
  }

  Widget _jobCard(SongGenerationJob job) {
    final status = job.normalizedStatus;
    final statusData = _statusData(status);
    final title = job.songTitle.trim().isNotEmpty
        ? job.songTitle
        : job.title.trim().isNotEmpty
            ? job.title
            : 'Canción sin título';
    final canPlay = status == SongGenerationStatus.ready &&
        job.songId != null &&
        onPlay != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Icon(statusData.$1, color: statusData.$2, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(statusData.$3,
                    style: TextStyle(color: statusData.$2, fontSize: 12)),
                if (status == SongGenerationStatus.error &&
                    job.errorMessage?.trim().isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'No se pudo completar esta generación.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          if (canPlay)
            IconButton(
              tooltip: 'Reproducir',
              onPressed: () => onPlay!(job.songId!, title),
              icon: const Icon(Icons.play_circle_fill,
                  color: Color(0xFFD97745), size: 30),
            ),
        ],
      ),
    );
  }

  Widget _message(
      {required IconData icon, required String text, Widget? action}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(color: Color(0xFF94A3B8))),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  (IconData, Color, String) _statusData(SongGenerationStatus status) {
    return switch (status) {
      SongGenerationStatus.queued => (
          Icons.schedule,
          const Color(0xFFF59E0B),
          'En cola'
        ),
      SongGenerationStatus.processing => (
          Icons.sync,
          const Color(0xFF38BDF8),
          'Procesando'
        ),
      SongGenerationStatus.ready => (
          Icons.check_circle,
          const Color(0xFF4ADE80),
          'Lista'
        ),
      SongGenerationStatus.noCredits => (
          Icons.credit_card_off,
          const Color(0xFFF87171),
          'Sin créditos'
        ),
      SongGenerationStatus.error => (
          Icons.error_outline,
          const Color(0xFFF87171),
          'Fallida'
        ),
    };
  }
}
