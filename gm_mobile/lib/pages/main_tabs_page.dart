import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_application_1/models/song.dart';
import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/song_service.dart';
import 'package:flutter_application_1/services/community_service.dart';
import 'package:flutter_application_1/models/karaoke.dart';
import 'package:flutter_application_1/models/karaoke_playback.dart';
import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/services/karaoke_service.dart';
import 'package:flutter_application_1/pages/karaoke_tab.dart';
import 'package:flutter_application_1/pages/home_tab.dart';
import 'package:flutter_application_1/pages/search_tab.dart';
import 'package:flutter_application_1/pages/create_page.dart';
import 'package:flutter_application_1/pages/faceswap_page.dart';
import 'package:flutter_application_1/pages/humming_page.dart';
import 'package:flutter_application_1/components/song_cover.dart';
import 'package:flutter_application_1/components/song_play_button.dart';
import 'package:flutter_application_1/components/song_status_badge.dart';
import 'package:flutter_application_1/components/song_empty_state.dart';
import 'package:flutter_application_1/components/global_mini_player.dart';
import 'package:flutter_application_1/models/global_player_state.dart';
// ─────────────────────────────────────────────────────────────────────────────
// NOTA: Este archivo reemplaza DashboardPage.
// En tu router cambia '/' o '/dashboard' para que apunte a MainTabsPage.
// ─────────────────────────────────────────────────────────────────────────────

class MainTabsPage extends StatefulWidget {
  const MainTabsPage({super.key});

  @override
  State<MainTabsPage> createState() => _MainTabsPageState();
}

class _MainTabsPageState extends State<MainTabsPage> {
  int _currentIndex = 0;
  int _libraryRefreshToken = 0;

  // ── Player compartido ──────────────────────────────────────────────────────
  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<GlobalPlayerState> _playerState =
      ValueNotifier(const GlobalPlayerState());
  ActiveTrack? _activeTrack;
  KaraokePlayback? _activeKaraoke;
  bool _isPlaying = false;
  bool _loadingPlay = false;
  int _unreadNotifications = 0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadUnreadNotifications();
    _player.onPlayerStateChanged.listen((s) {
      if (!mounted) return;
      setState(() => _isPlaying = s == PlayerState.playing);
      _syncPlayerState();
    });
    _player.onPositionChanged.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
      _syncPlayerState();
    });
    _player.onDurationChanged.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d);
      _syncPlayerState();
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _playerState.dispose();
    super.dispose();
  }

  void _syncPlayerState() {
    _playerState.value = GlobalPlayerState(
      track: _activeTrack,
      isPlaying: _isPlaying,
      isLoading: _loadingPlay,
      position: _position,
      duration: _duration,
    );
  }

  void _closePlayer() {
    _player.stop();
    setState(() {
      _activeTrack = null;
      _isPlaying = false;
      _loadingPlay = false;
      _position = Duration.zero;
      _duration = Duration.zero;
    });
    _syncPlayerState();
  }

  // ── Reproducir cualquier canción (biblioteca o comunidad) ──────────────────
  Future<void> playTrack(ActiveTrack track) async {
    if (_activeTrack?.id == track.id) {
      _isPlaying ? await _player.pause() : await _player.resume();
      return;
    }
    setState(() {
      _loadingPlay = true;
      _activeTrack = track;
      _activeKaraoke = null;
    });
    _syncPlayerState();
    final url = track.url ?? await _resolveUrl(track);
    if (url != null) {
      await _player.play(UrlSource(url));
    } else {
      setState(() => _activeTrack = null);
      _syncPlayerState();
    }
    setState(() => _loadingPlay = false);
    _syncPlayerState();
  }

  Future<void> _playGeneratedSong(String songId, String title) {
    return playTrack(ActiveTrack(
      id: songId,
      title: title,
      source: TrackSource.library,
    ));
  }

  Future<void> _playHummingVersion(String jobId, HummingVersion version) {
    return playTrack(ActiveTrack(
      id: 'humming:$jobId:${version.number}',
      title: 'Tarareo · Versión ${version.number}',
      url: version.audioUrl,
      source: TrackSource.library,
    ));
  }

  void _handleSongReady() {
    setState(() => _libraryRefreshToken++);
  }

  Future<void> playKaraoke(KaraokeLibraryItem item) async {
    if (_activeKaraoke?.id == item.karaokeId) {
      _isPlaying ? await _player.pause() : await _player.resume();
      return;
    }
    setState(() {
      _loadingPlay = true;
      _activeTrack = null;
      _activeKaraoke = null;
    });
    final playback = await KaraokeService.getPlay(item.karaokeId);
    if (!mounted) return;
    if (playback == null) {
      setState(() => _loadingPlay = false);
      _showMessage('Este Karaoke todavía no tiene audio disponible.');
      return;
    }
    try {
      await _player.play(UrlSource(playback.instrumentalUrl));
      setState(() {
        _activeKaraoke = playback;
        _loadingPlay = false;
      });
    } catch (_) {
      setState(() {
        _activeKaraoke = null;
        _loadingPlay = false;
      });
      _showMessage('No se pudo reproducir el Karaoke.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showKaraokeLyrics() {
    final playback = _activeKaraoke;
    if (playback == null) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF111827),
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(playback.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Text(
                  playback.lyrics?.trim().isNotEmpty == true
                      ? playback.lyrics!
                      : 'Esta canción no tiene letra disponible.',
                  style: const TextStyle(
                      color: Color(0xFFE2E8F0), height: 1.6, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<String?> _resolveUrl(ActiveTrack track) async {
    if (track.source == TrackSource.library) {
      return SongService.getPlayUrl(track.id);
    } else {
      return CommunityService.getPlayUrl(track.id);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _loadUnreadNotifications() async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('${AppConfig.baseUrl}/api/notifications/'),
    );
    if (!mounted || response.statusCode != 200) return;
    try {
      final data = jsonDecode(response.body);
      final count =
          data is Map ? int.tryParse('${data['unread_count']}') ?? 0 : 0;
      setState(() => _unreadNotifications = count);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────────────────
            _AppHeader(
              onLogout: _logout,
              unreadCount: _unreadNotifications,
              onNotificationsOpened: _loadUnreadNotifications,
            ),
            // ── Contenido de cada tab ──────────────────────────────────────
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  HomeTab(
                    activeTrackId: _activeTrack?.id,
                    isPlaying: _isPlaying,
                    isLoading: _loadingPlay,
                    onPlay: (song) => playTrack(ActiveTrack.fromLibrary(song)),
                    onCreate: () => setState(() => _currentIndex = 2),
                    onLibrary: () => setState(() => _currentIndex = 3),
                    onFaceSwap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FaceSwapPage()),
                    ),
                    onHumming: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HummingPage(
                          onPlayVersion: _playHummingVersion,
                          onPlaySavedSong: _playGeneratedSong,
                          onSongSaved: _handleSongReady,
                          playerState: _playerState,
                          onClosePlayer: _closePlayer,
                          onPlayActiveTrack: () => playTrack(_activeTrack!),
                        ),
                      ),
                    ),
                    onUnavailableTool: () => _showMessage(
                      'Esta herramienta estará disponible en la app móvil próximamente.',
                    ),
                  ),
                  SearchTab(
                    activeTrackId: _activeTrack?.id,
                    isPlaying: _isPlaying,
                    onPlay: (song) =>
                        playTrack(ActiveTrack.fromCommunity(song)),
                  ),
                  CreatePage(
                    onSongReady: _handleSongReady,
                    onPlayGeneratedSong: _playGeneratedSong,
                    onPlayHummingVersion: _playHummingVersion,
                    onHummingSongSaved: _handleSongReady,
                    playerState: _playerState,
                    onClosePlayer: _closePlayer,
                    onPlayActiveTrack: () => playTrack(_activeTrack!),
                  ),
                  LibraryTab(
                    player: _player,
                    activeTrack: _activeTrack,
                    isPlaying: _isPlaying,
                    onPlay: playTrack,
                    refreshToken: _libraryRefreshToken,
                  ),
                  KaraokeTab(onPlayKaraoke: playKaraoke),
                ],
              ),
            ),
            // ── Mini-player compartido ─────────────────────────────────────
            if (_activeTrack != null)
              GlobalMiniPlayer(
                state: _playerState.value,
                onPlayPause: () => playTrack(_activeTrack!),
                onClose: _closePlayer,
              ),
            if (_activeKaraoke != null)
              _KaraokeMiniPlayer(
                playback: _activeKaraoke!,
                isPlaying: _isPlaying,
                loadingPlay: _loadingPlay,
                position: _position,
                duration: _duration,
                onPlayPause: () => playKaraoke(KaraokeLibraryItem(
                  karaokeId: _activeKaraoke!.id,
                  songId: _activeKaraoke!.songId,
                  title: _activeKaraoke!.title,
                  status: 'ready',
                )),
                onLyrics: _showKaraokeLyrics,
                onClose: () {
                  _player.stop();
                  setState(() => _activeKaraoke = null);
                },
              ),
            NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              backgroundColor: const Color(0xFF0F172A),
              indicatorColor: const Color(0x33D97745),
              elevation: 0,
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Inicio',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: 'Buscar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome),
                  label: 'Crear',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music),
                  label: 'Biblioteca',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mic_none_outlined),
                  selectedIcon: Icon(Icons.mic),
                  label: 'Karaoke',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HEADER GLOBAL
// ─────────────────────────────────────────────────────────────────────────────

class _AppHeader extends StatefulWidget {
  final VoidCallback onLogout;
  final int unreadCount;
  final VoidCallback onNotificationsOpened;

  const _AppHeader({
    required this.onLogout,
    required this.unreadCount,
    required this.onNotificationsOpened,
  });

  @override
  State<_AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<_AppHeader> {
  late final Future<Map<String, dynamic>?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
        future: _userFuture,
        builder: (context, snapshot) {
          final user = snapshot.data ?? const <String, dynamic>{};
          final name = (user['full_name'] ?? user['username'] ?? 'Usuario')
              .toString()
              .trim();
          final email = (user['email'] ?? '').toString();
          final credits = user['credit_balance'] ?? user['credits'] ?? 0;
          final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
          return _buildHeader(context, name, email, credits, initial);
        });
  }

  Widget _buildHeader(BuildContext context, String name, String email,
      Object credits, String initial) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                'assets/icon/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 9),
              const Text(
                'MusicAI',
                style: TextStyle(
                  color: Color(0xFFD97745),
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          tooltip: 'Notificaciones',
                          onPressed: () async {
                            await Navigator.pushNamed(
                                context, '/notifications');
                            widget.onNotificationsOpened();
                          },
                          icon: const Icon(Icons.notifications_none_outlined,
                              color: Color(0xFFF8FAFC), size: 25),
                        ),
                        if (widget.unreadCount > 0)
                          Positioned(
                            right: 1,
                            top: 1,
                            child: Container(
                              constraints: const BoxConstraints(
                                  minWidth: 17, minHeight: 17),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFB7185),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                    color: const Color(0xFF070B14), width: 2),
                              ),
                              child: Text(
                                widget.unreadCount > 99
                                    ? '99+'
                                    : '${widget.unreadCount}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Cuenta',
                      color: const Color(0xFF172033),
                      offset: const Offset(0, 46),
                      onSelected: (value) {
                        if (value == 'profile') {
                          Navigator.pushNamed(context, '/profile');
                        } else if (value == 'notifications') {
                          Navigator.pushNamed(context, '/notifications')
                              .then((_) => widget.onNotificationsOpened());
                        } else if (value == 'logout') {
                          widget.onLogout();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem<String>(
                          enabled: false,
                          height: 72,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 21,
                                backgroundColor: const Color(0x33D97745),
                                child: Text(initial,
                                    style: const TextStyle(
                                        color: Color(0xFFD97745),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700)),
                                    if (email.isNotEmpty)
                                      Text(email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Color(0xFF94A3B8),
                                              fontSize: 11)),
                                    const SizedBox(height: 2),
                                    Text('$credits créditos',
                                        style: const TextStyle(
                                            color: Color(0xFFD97745),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem<String>(
                          value: 'profile',
                          height: 44,
                          child: Row(children: [
                            Icon(Icons.person_outline,
                                color: Color(0xFFD97745), size: 20),
                            SizedBox(width: 12),
                            Text('Perfil',
                                style: TextStyle(color: Colors.white)),
                          ]),
                        ),
                        const PopupMenuItem<String>(
                          value: 'notifications',
                          height: 44,
                          child: Row(children: [
                            Icon(Icons.notifications_none_outlined,
                                color: Color(0xFFD97745), size: 20),
                            SizedBox(width: 12),
                            Text('Notificaciones',
                                style: TextStyle(color: Colors.white)),
                          ]),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'logout',
                          height: 44,
                          child: const Row(children: [
                            Icon(Icons.logout,
                                color: Color(0xFFFB7185), size: 20),
                            SizedBox(width: 12),
                            Text('Cerrar sesión',
                                style: TextStyle(color: Color(0xFFFB7185))),
                          ]),
                        ),
                      ],
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0x33D97745),
                        child: Text(initial,
                            style: const TextStyle(
                                color: Color(0xFFD97745),
                                fontSize: 15,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 1 — BIBLIOTECA
// ─────────────────────────────────────────────────────────────────────────────

class LibraryTab extends StatefulWidget {
  final AudioPlayer player;
  final ActiveTrack? activeTrack;
  final bool isPlaying;
  final Future<void> Function(ActiveTrack) onPlay;
  final int refreshToken;

  const LibraryTab({
    super.key,
    required this.player,
    required this.activeTrack,
    required this.isPlaying,
    required this.onPlay,
    this.refreshToken = 0,
  });

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<LibrarySong> _songs = [];
  bool _loading = true;
  String? _error;
  String _search = '';
  String _sort = 'recent';

  @override
  void didUpdateWidget(covariant LibraryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadLibrary();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final songs = await SongService.getLibrary(throwOnError: true);
      if (mounted) {
        setState(() {
          _songs = songs;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No se pudo cargar tu biblioteca.';
        });
      }
    }
  }

  Future<void> _deleteSong(LibrarySong song) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Eliminar canción',
            style: TextStyle(color: Colors.white)),
        content: Text(
            '¿Eliminar "${song.title}"? Esta acción no se puede deshacer.',
            style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;
    final ok = await SongService.deleteSong(song.id);
    if (ok && mounted) {
      setState(() => _songs.removeWhere((s) => s.id == song.id));
    }
  }

  List<LibrarySong> get _filtered {
    var list = _songs.where((s) {
      final q = _search.toLowerCase();
      return s.title.toLowerCase().contains(q) ||
          (s.description?.toLowerCase().contains(q) ?? false) ||
          (s.genre?.toLowerCase().contains(q) ?? false);
    }).toList();
    if (_sort == 'recent') {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_sort == 'oldest') {
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } else if (_sort == 'title') {
      list.sort((a, b) => a.title.compareTo(b.title));
    }
    return list;
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      const m = [
        'ene',
        'feb',
        'mar',
        'abr',
        'may',
        'jun',
        'jul',
        'ago',
        'sep',
        'oct',
        'nov',
        'dic'
      ];
      return '${d.day} ${m[d.month - 1]} ${d.year}';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      color: const Color(0xFFD97745),
      backgroundColor: const Color(0xFF0F172A),
      onRefresh: _loadLibrary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                _songs.isEmpty
                    ? 'Aún no has generado ninguna canción'
                    : '${_songs.length} canción${_songs.length != 1 ? 'es' : ''} generada${_songs.length != 1 ? 's' : ''}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ),
          ),
          if (_error != null)
            SliverToBoxAdapter(
              child: _ErrorBanner(message: _error!),
            ),
          if (!_loading && _songs.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  children: [
                    _SearchField(
                      onChanged: (v) => setState(() => _search = v),
                    ),
                    const SizedBox(height: 10),
                    _SortRow(
                      current: _sort,
                      onChanged: (v) => setState(() => _sort = v),
                    ),
                  ],
                ),
              ),
            ),
          if (_loading)
            SliverToBoxAdapter(child: _SkeletonGrid())
          else if (_filtered.isEmpty)
            SliverToBoxAdapter(
              child: SongEmptyState(
                title: _search.isNotEmpty
                    ? 'Sin resultados'
                    : 'Tu biblioteca está vacía',
                message: _search.isNotEmpty
                    ? 'Prueba con otro término.'
                    : 'Genera tu primera canción.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20)
                  .copyWith(bottom: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final song = _filtered[i];
                    final isActive = widget.activeTrack?.id == song.id;
                    return _LibrarySongCard(
                      song: song,
                      isActive: isActive,
                      isPlaying: isActive && widget.isPlaying,
                      formatDate: _formatDate,
                      onPlay: () =>
                          widget.onPlay(ActiveTrack.fromLibrary(song)),
                      onDelete: () => _deleteSong(song),
                      onPublish: (val) async {
                        final ok = await SongService.togglePublic(song.id, val);
                        if (ok && mounted) {
                          setState(() => song.isPublic = val);
                        }
                      },
                    );
                  },
                  childCount: _filtered.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CARD DE BIBLIOTECA
// ─────────────────────────────────────────────────────────────────────────────

class _LibrarySongCard extends StatefulWidget {
  final LibrarySong song;
  final bool isActive;
  final bool isPlaying;
  final String Function(String) formatDate;
  final VoidCallback onPlay;
  final VoidCallback onDelete;
  final void Function(bool) onPublish;

  const _LibrarySongCard({
    required this.song,
    required this.isActive,
    required this.isPlaying,
    required this.formatDate,
    required this.onPlay,
    required this.onDelete,
    required this.onPublish,
  });

  @override
  State<_LibrarySongCard> createState() => _LibrarySongCardState();
}

class _LibrarySongCardState extends State<_LibrarySongCard> {
  String? _thumbUrl;
  bool _useAlbumCover = false;

  @override
  void initState() {
    super.initState();
    _fetchThumb();
  }

  Future<void> _fetchThumb() async {
    final isMixExport =
        widget.song.audioS3Key?.startsWith('mix-exports/') == true;
    if (widget.song.sourceType == 'uploaded' || isMixExport) {
      if (mounted) setState(() => _useAlbumCover = true);
      return;
    }
    final url = widget.song.thumbnailUrl ??
        await SongService.getThumbnailUrl(widget.song.id);
    if (mounted && url != null) setState(() => _thumbUrl = url);
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: widget.isActive
            ? Border.all(color: const Color(0xFFD97745), width: 1.5)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SongCover(
                    imageUrl: _thumbUrl, useAlbumCoverFallback: _useAlbumCover),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.85)
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(song.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: song.tagNames.take(2).map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(tag,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 9)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: SongPlayButton(
                    onPressed: widget.onPlay,
                    isPlaying: widget.isPlaying,
                    backgroundColor: widget.isActive
                        ? const Color(0xFFD97745)
                        : Colors.white.withValues(alpha: 0.9),
                    iconColor: widget.isActive ? Colors.white : Colors.black,
                    size: 36,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Text(widget.formatDate(song.createdAt),
                        style:
                            TextStyle(color: Colors.grey[600], fontSize: 10)),
                    if (widget.isActive) ...[
                      const SizedBox(width: 6),
                      const SongStatusBadge(label: 'Activo'),
                    ],
                  ]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => widget.onPublish(!song.isPublic),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: song.isPublic
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: song.isPublic
                                  ? Colors.green.withValues(alpha: 0.5)
                                  : Colors.grey.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                song.isPublic ? Icons.public : Icons.upload,
                                size: 10,
                                color: song.isPublic
                                    ? Colors.green
                                    : Colors.grey[400],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                song.isPublic ? 'Publicada' : 'Publicar',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: song.isPublic
                                      ? Colors.green
                                      : Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onDelete,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.delete_outline,
                              size: 16, color: Colors.grey[500]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MINI-PLAYER UNIFICADO
// ─────────────────────────────────────────────────────────────────────────────

class _KaraokeMiniPlayer extends StatelessWidget {
  final KaraokePlayback playback;
  final bool isPlaying;
  final bool loadingPlay;
  final Duration position;
  final Duration duration;
  final VoidCallback onPlayPause;
  final VoidCallback onLyrics;
  final VoidCallback onClose;

  const _KaraokeMiniPlayer({
    required this.playback,
    required this.isPlaying,
    required this.loadingPlay,
    required this.position,
    required this.duration,
    required this.onPlayPause,
    required this.onLyrics,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final hasLyrics = playback.lyrics?.trim().isNotEmpty == true;

    return Dismissible(
      key: ValueKey('karaoke-mini-player-${playback.id}'),
      direction: DismissDirection.horizontal,
      background: const SizedBox.shrink(),
      secondaryBackground: const SizedBox.shrink(),
      onDismissed: (_) => onClose(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF172033),
          border: Border(
              top: BorderSide(
                  color: const Color(0xFFD97745).withValues(alpha: 0.5))),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF334155),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFD97745)),
              minHeight: 3,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const SongCover(
                    imageUrl: null,
                    useAlbumCoverFallback: true,
                    width: 44,
                    height: 44,
                    radius: 8),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(playback.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                      const SizedBox(height: 4),
                      const Text('Karaoke · Instrumental',
                          style: TextStyle(
                              color: Color(0xFFD97745),
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                // Text('${_fmt(position)} / ${_fmt(duration)}',
                //     style: const TextStyle(
                //         color: Color(0xFF64748B), fontSize: 10)),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Ver letra',
                  onPressed: hasLyrics ? onLyrics : null,
                  icon: const Icon(Icons.lyrics_outlined),
                  color: const Color(0xFFD97745),
                  disabledColor: const Color(0xFF475569),
                ),
                IconButton(
                  tooltip: isPlaying ? 'Pausar' : 'Reproducir',
                  onPressed: onPlayPause,
                  icon: Icon(loadingPlay
                      ? Icons.hourglass_empty
                      : (isPlaying ? Icons.pause : Icons.play_arrow)),
                  color: Colors.white,
                  style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFD97745)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS REUTILIZABLES (BIBLIOTECA)
// ─────────────────────────────────────────────────────────────────────────────

class _SearchField extends StatelessWidget {
  final void Function(String) onChanged;

  const _SearchField({
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: TextField(
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Buscar en tu biblioteca...',
          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600], size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  final String current;
  final void Function(String) onChanged;

  const _SortRow({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _btn('recent', 'Recientes'),
        const SizedBox(width: 8),
        _btn('oldest', 'Antiguas'),
        const SizedBox(width: 8),
        _btn('title', 'A–Z'),
      ],
    );
  }

  Widget _btn(String value, String label) {
    final active = current == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? Colors.white : Colors.grey[700]!),
        ),
        child: Text(label,
            style: TextStyle(
                color: active ? Colors.black : Colors.grey[400],
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SkeletonGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.62,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
