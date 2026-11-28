import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/song_creation_config.dart';

class SongCreationContent extends StatelessWidget {
  final SongCreationMode mode;
  final TextEditingController descriptionController;
  final TextEditingController promptController;
  final TextEditingController lyricsController;
  final TextEditingController describedLyricsController;

  const SongCreationContent({
    super.key,
    required this.mode,
    required this.descriptionController,
    required this.promptController,
    required this.lyricsController,
    required this.describedLyricsController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (mode == SongCreationMode.description)
          _field(
            controller: descriptionController,
            label: 'Describe tu idea',
            placeholder: 'Ej. Un viaje nocturno entre soledad y esperanza...',
            maxLines: 5,
          ),
        if (mode != SongCreationMode.description) ...[
          _field(
            controller: promptController,
            label: 'Dirección musical',
            placeholder: 'Ej. Synthwave oscuro con bajo potente...',
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          _field(
            controller: mode == SongCreationMode.exactLyrics
                ? lyricsController
                : describedLyricsController,
            label: mode == SongCreationMode.exactLyrics
                ? 'Tu letra'
                : 'Idea para la letra',
            placeholder: mode == SongCreationMode.exactLyrics
                ? 'Escribe aquí la letra completa...'
                : 'Ej. Dos personas esperan reencontrarse bajo las estrellas...',
            maxLines: 8,
          ),
        ],
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required int maxLines,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines == 2 ? 1 : 3,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: _decoration(placeholder),
        ),
      ],
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD97745)),
        ),
        contentPadding: const EdgeInsets.all(14),
      );
}
