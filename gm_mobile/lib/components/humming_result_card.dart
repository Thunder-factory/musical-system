import 'package:flutter/material.dart';

import 'package:flutter_application_1/models/humming.dart';

typedef HummingVersionPlayCallback = Future<void> Function(
  HummingVersion version,
  HummingChooseResult? savedSong,
);

class HummingResultCard extends StatefulWidget {
  final HummingJob job;
  final HummingVersionPlayCallback? onPlay;
  final Future<HummingChooseResult?> Function(int versionNumber) onSave;
  final ValueChanged<HummingChooseResult>? onSaved;
  final String? activeTrackId;
  final bool isPlaying;
  final bool isLoading;

  const HummingResultCard({
    super.key,
    required this.job,
    required this.onSave,
    this.onPlay,
    this.onSaved,
    this.activeTrackId,
    this.isPlaying = false,
    this.isLoading = false,
  });

  @override
  State<HummingResultCard> createState() => _HummingResultCardState();
}

class _HummingResultCardState extends State<HummingResultCard> {
  int? _savingVersion;
  int? _savedVersion;
  HummingChooseResult? _savedSong;

  @override
  Widget build(BuildContext context) {
    final versions = widget.job.versions;
    if (versions.isEmpty) return _emptyResult();
    final primary = versions.first;
    final alternatives = versions.skip(1).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF123225),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D6A4F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF4ADE80), size: 21),
              SizedBox(width: 8),
              Text(
                'Tu canción está lista',
                style: TextStyle(
                  color: Color(0xFFBBF7D0),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _versionTile(primary, primary: true),
          if (alternatives.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Otras versiones',
                style: TextStyle(
                    color: Color(0xFFBBF7D0), fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...alternatives.map(_versionTile),
          ],
        ],
      ),
    );
  }

  Widget _versionTile(HummingVersion version, {bool primary = false}) {
    final isSaving = _savingVersion == version.number;
    final isSaved = _savedVersion == version.number;
    final hummingTrackId = 'humming:${widget.job.id}:${version.number}';
    final savedTrackId = isSaved ? _savedSong?.songId : null;
    final isActive = widget.activeTrackId == hummingTrackId ||
        (savedTrackId != null && widget.activeTrackId == savedTrackId);
    final icon = widget.isLoading && isActive
        ? null
        : (isActive && widget.isPlaying
            ? Icons.pause_circle_filled
            : Icons.play_circle_fill);
    return Container(
      margin: EdgeInsets.only(bottom: primary ? 0 : 6),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: primary ? const Color(0xFF1B4937) : const Color(0xFF163629),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Icon(primary ? Icons.star : Icons.music_note,
              color:
                  primary ? const Color(0xFFFCD34D) : const Color(0xFF86EFAC),
              size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              primary ? 'Versión principal' : 'Versión ${version.number}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          if (widget.onPlay != null)
            IconButton(
              tooltip: isActive && widget.isPlaying ? 'Pausar' : 'Reproducir',
              onPressed: isSaving
                  ? null
                  : () => widget.onPlay!(version, isSaved ? _savedSong : null),
              icon: widget.isLoading && isActive
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(icon),
              color: const Color(0xFFD97745),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
            ),
          OutlinedButton(
            onPressed: isSaving || _savedVersion != null
                ? null
                : () => _saveVersion(version.number),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFBBF7D0),
              side: const BorderSide(color: Color(0xFF4D9A70)),
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isSaved ? 'Guardada' : 'Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveVersion(int versionNumber) async {
    setState(() => _savingVersion = versionNumber);
    final saved = await widget.onSave(versionNumber);
    if (!mounted) return;
    setState(() => _savingVersion = null);
    if (saved == null) return;
    setState(() {
      _savedVersion = versionNumber;
      _savedSong = saved;
    });
    widget.onSaved?.call(saved);
  }

  Widget _emptyResult() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: const Text(
        'El trabajo terminó, pero todavía no hay versiones disponibles.',
        style: TextStyle(color: Color(0xFF94A3B8)),
      ),
    );
  }
}
