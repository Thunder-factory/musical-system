import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_application_1/pages/faceswap_page.dart';
import 'package:flutter_application_1/pages/humming_page.dart';
import 'package:flutter_application_1/pages/song_generation_page.dart';
import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/models/global_player_state.dart';

class CreatePage extends StatelessWidget {
  final VoidCallback? onSongReady;
  final Future<void> Function(String songId, String title)? onPlayGeneratedSong;
  final Future<void> Function(String jobId, HummingVersion version)?
      onPlayHummingVersion;
  final VoidCallback? onHummingSongSaved;
  final ValueListenable<GlobalPlayerState>? playerState;
  final VoidCallback? onClosePlayer;
  final VoidCallback? onPlayActiveTrack;

  const CreatePage({
    super.key,
    this.onSongReady,
    this.onPlayGeneratedSong,
    this.onPlayHummingVersion,
    this.onHummingSongSaved,
    this.playerState,
    this.onClosePlayer,
    this.onPlayActiveTrack,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        const Text(
          'Crea algo nuevo',
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Elige una herramienta para comenzar tu próxima experiencia musical.',
          style: TextStyle(color: Color(0xFF94A3B8), height: 1.4),
        ),
        const SizedBox(height: 24),
        _CreateOption(
          icon: Icons.auto_awesome,
          title: 'Generar canción',
          description: 'Crea una canción a partir de una idea o descripción.',
          color: const Color(0xFFD97745),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SongGenerationPage(
                onSongReady: onSongReady,
                onPlayGeneratedSong: onPlayGeneratedSong,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CreateOption(
          icon: Icons.graphic_eq,
          title: 'Tarareo',
          description: 'Convierte un tarareo en una canción con IA.',
          color: Color(0xFFD97745),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HummingPage(
                onPlayVersion: onPlayHummingVersion,
                onPlaySavedSong: onPlayGeneratedSong,
                onSongSaved: onHummingSongSaved,
                playerState: playerState,
                onClosePlayer: onClosePlayer,
                onPlayActiveTrack: onPlayActiveTrack,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CreateOption(
          icon: Icons.face_retouching_natural,
          title: 'Cambiar rostro',
          description:
              'Usa tu rostro en un video de plantilla o en un clip propio.',
          color: const Color(0xFFD97745),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FaceSwapPage()),
          ),
        ),
      ],
    );
  }
}

class _CreateOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback? onTap;

  const _CreateOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: enabled,
      enabled: enabled,
      label: title,
      hint: enabled ? 'Abrir herramienta' : 'Próximamente',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  enabled ? const Color(0xFF334155) : const Color(0xFF1E293B),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: enabled ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon,
                    color: color.withValues(alpha: enabled ? 1 : 0.5)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: enabled ? Colors.white : const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        height: 1.35,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (enabled)
                const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
            ],
          ),
        ),
      ),
    );
  }
}
