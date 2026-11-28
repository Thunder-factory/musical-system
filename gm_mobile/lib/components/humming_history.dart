import 'package:flutter/material.dart';

import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/components/humming_history_item.dart';

class HummingHistory extends StatelessWidget {
  final List<HummingJob> jobs;
  final bool loading;
  final String? error;
  final Future<void> Function()? onRefresh;
  final ValueChanged<HummingJob>? onOpenResult;
  final Future<void> Function(HummingJob job, HummingVersion version)? onPlay;
  final String? selectedJobId;
  final String? activeTrackId;
  final bool isPlaying;
  final bool isLoading;

  const HummingHistory({
    super.key,
    required this.jobs,
    this.loading = false,
    this.error,
    this.onRefresh,
    this.onOpenResult,
    this.onPlay,
    this.selectedJobId,
    this.activeTrackId,
    this.isPlaying = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFD97745)),
        ),
      );
    }
    if (error != null) {
      return Row(
        children: [
          const Expanded(
            child: Text('No se pudo cargar el historial.',
                style: TextStyle(color: Color(0xFFF87171))),
          ),
          if (onRefresh != null)
            TextButton(onPressed: onRefresh, child: const Text('Reintentar')),
        ],
      );
    }
    if (jobs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Todavía no tienes tarareos anteriores.',
            style: TextStyle(color: Color(0xFF94A3B8))),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 360),
      child: Scrollbar(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            return HummingHistoryItem(
              job: job,
              selected: job.id == selectedJobId,
              onOpenResult: onOpenResult,
              onPlay: onPlay,
              activeTrackId: activeTrackId,
              isPlaying: isPlaying,
              isLoading: isLoading,
            );
          },
        ),
      ),
    );
  }
}
