import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/home/active_process_card.dart';
import 'package:flutter_application_1/components/home/quick_tool_card.dart';
import 'package:flutter_application_1/components/home/recent_song_card.dart';
import 'package:flutter_application_1/components/song_empty_state.dart';
import 'package:flutter_application_1/models/song.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/song_service.dart';

class HomeTab extends StatefulWidget {
  final String? activeTrackId;
  final bool isPlaying;
  final bool isLoading;
  final Future<void> Function(LibrarySong song) onPlay;
  final VoidCallback onCreate;
  final VoidCallback onLibrary;
  final VoidCallback onFaceSwap;
  final VoidCallback onHumming;
  final VoidCallback onUnavailableTool;

  const HomeTab({
    super.key,
    required this.activeTrackId,
    required this.isPlaying,
    required this.isLoading,
    required this.onPlay,
    required this.onCreate,
    required this.onLibrary,
    required this.onFaceSwap,
    required this.onHumming,
    required this.onUnavailableTool,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _user;
  List<LibrarySong> _songs = [];
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    final results =
        await Future.wait([AuthService.getUser(), SongService.getLibrary()]);
    if (!mounted) return;
    setState(() {
      _user = results[0] as Map<String, dynamic>?;
      _songs = (results[1] as List<LibrarySong>)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _loading = false;
      _error = _user == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recent = _songs.take(5).toList();
    final active = _songs
        .where((song) => song.status == 'queued' || song.status == 'processing')
        .toList();
    final firstName = (_user?['full_name'] ?? _user?['username'] ?? 'creador')
        .toString()
        .split(' ')
        .first;
    final credits = _user?['credit_balance'] ?? _user?['credits'] ?? 0;

    return RefreshIndicator(
      color: const Color(0xFFD97745),
      backgroundColor: const Color(0xFF111827),
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        children: [
          Text('Hola, $firstName',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          const Text('Continúa creando tu próxima idea.',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 16),
          Row(children: [
            _InfoPill(icon: Icons.stars_outlined, label: '$credits créditos'),
            const Spacer(),
            TextButton(
                onPressed: widget.onLibrary, child: const Text('Biblioteca')),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: widget.onCreate,
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text('Crear canción',
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97745),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
            ),
          ),
          if (active.isNotEmpty) ...[
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Procesos activos'),
            const SizedBox(height: 10),
            ...active.map((song) => ActiveProcessCard(song: song)),
          ],
          const SizedBox(height: 24),
          const _SectionTitle(
              title: 'Actividad reciente', action: 'Biblioteca'),
          const SizedBox(height: 12),
          if (_loading)
            const SizedBox(
                height: 154,
                child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFD97745))))
          else if (_error)
            _InlineMessage(
                message: 'No se pudo cargar tu actividad.', onRetry: _load)
          else if (recent.isEmpty)
            const SongEmptyState(
                title: 'Aún no tienes canciones',
                message: 'Crea tu primera canción desde Inicio.')
          else
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recent.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) {
                  final song = recent[index];
                  return RecentSongCard(
                    song: song,
                    onPlay: () => widget.onPlay(song),
                    isActive: widget.activeTrackId == song.id,
                    isPlaying:
                        widget.activeTrackId == song.id && widget.isPlaying,
                    isLoading:
                        widget.isLoading && widget.activeTrackId == song.id,
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Accesos rápidos'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 82,
            children: [
              QuickToolCard(
                  icon: Icons.graphic_eq,
                  title: 'Separar pistas',
                  subtitle: 'Próximamente',
                  onTap: widget.onUnavailableTool,
                  available: false),
              QuickToolCard(
                  icon: Icons.tune,
                  title: 'Mix DJ',
                  subtitle: 'Próximamente',
                  onTap: widget.onUnavailableTool,
                  available: false),
              QuickToolCard(
                  icon: Icons.mic_none,
                  title: 'Tararear',
                  subtitle: 'Crear canción',
                  onTap: widget.onHumming),
              QuickToolCard(
                  icon: Icons.face_retouching_natural,
                  title: 'Cambiar rostro',
                  subtitle: 'Crear video',
                  onTap: widget.onFaceSwap),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF243244))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: const Color(0xFFD97745), size: 17),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 12,
                  fontWeight: FontWeight.w600))
        ]),
      );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  const _SectionTitle({required this.title, this.action});

  @override
  Widget build(BuildContext context) => Row(children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        if (action != null) ...[
          const Spacer(),
          Text(action!,
              style: const TextStyle(
                  color: Color(0xFFD97745),
                  fontSize: 12,
                  fontWeight: FontWeight.w600))
        ]
      ]);
}

class _InlineMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _InlineMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Expanded(
              child: Text(message,
                  style:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 13))),
          if (onRetry != null)
            IconButton(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, color: Color(0xFFD97745)),
                tooltip: 'Reintentar')
        ]),
      );
}
