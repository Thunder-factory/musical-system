import 'package:flutter/material.dart';

class SongGenerationResultCard extends StatelessWidget {
  final String title;
  final VoidCallback? onPlay;
  final VoidCallback onNewSong;

  const SongGenerationResultCard({
    super.key,
    required this.title,
    required this.onPlay,
    required this.onNewSong,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF123225),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D6A4F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF4ADE80), size: 20),
              SizedBox(width: 8),
              Text('Tu canción está lista',
                  style: TextStyle(
                      color: Color(0xFFBBF7D0), fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 14),
          Row(
            children: [
              if (onPlay != null)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onPlay,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Reproducir'),
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2D6A4F),
                        foregroundColor: Colors.white),
                  ),
                ),
              if (onPlay != null) const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onNewSong,
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva canción'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFBBF7D0),
                      side: const BorderSide(color: Color(0xFF2D6A4F))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
