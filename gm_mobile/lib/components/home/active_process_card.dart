import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/song.dart';

class ActiveProcessCard extends StatelessWidget {
  final LibrarySong song;

  const ActiveProcessCard({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    final processing = song.status == 'processing';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF243244)),
      ),
      child: Row(
        children: [
          Icon(processing ? Icons.sync : Icons.schedule,
              color: const Color(0xFFD97745), size: 19),
          const SizedBox(width: 10),
          Expanded(
              child: Text(song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600))),
          Text(processing ? 'Procesando' : 'En cola',
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
        ],
      ),
    );
  }
}
