import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/community_search_bar.dart';
import 'package:flutter_application_1/components/community_song_card.dart';
import 'package:flutter_application_1/components/song_empty_state.dart';
import 'package:flutter_application_1/models/community_models.dart';
import 'package:flutter_application_1/services/community_service.dart';

class SearchTab extends StatefulWidget {
  final Object? activeTrackId;
  final bool isPlaying;
  final Future<void> Function(CommunitySongModel) onPlay;

  const SearchTab({
    super.key,
    required this.activeTrackId,
    required this.isPlaying,
    required this.onPlay,
  });

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _searchController = TextEditingController();
  static const _tags = [
    'Todos',
    'Trending',
    'reggaeton',
    'lofi',
    'techno',
    'pop',
    'rock',
    'electronic',
  ];
  Timer? _debounce;
  List<CommunitySongModel> _songs = [];
  bool _loading = true;
  bool _error = false;
  bool _loadingMore = false;
  bool _hasNext = false;
  int _page = 1;
  String _activeTag = 'Todos';

  @override
  void initState() {
    super.initState();
    _load(page: 1);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _load(page: 1));
  }

  void _changeTag(String tag) {
    setState(() => _activeTag = tag);
    _load(page: 1);
  }

  Future<void> _load({required int page, bool append = false}) async {
    if (append) {
      setState(() => _loadingMore = true);
    } else {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    final result = await CommunityService.getFeed(
      page: page,
      tag: _activeTag == 'Todos' || _activeTag == 'Trending' ? '' : _activeTag,
      search: _searchController.text.trim(),
    );
    if (!mounted) return;
    if (result == null) {
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _songs = append ? [..._songs, ...result.results] : result.results;
      _hasNext = result.hasNext;
      _page = page;
      _loading = false;
      _loadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      color: const Color(0xFFD97745),
      backgroundColor: const Color(0xFF111827),
      onRefresh: () => _load(page: 1),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Buscar',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  const Text('Descubre canciones de la comunidad.',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
                  const SizedBox(height: 16),
                  CommunitySearchBar(
                      controller: _searchController,
                      onChanged: _onSearchChanged),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 35,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _tags.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, index) {
                        final tag = _tags[index];
                        return _TagChip(
                          label: tag,
                          selected: tag == _activeTag,
                          onTap: () => _changeTag(tag),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFD97745))))
          else if (_error)
            SliverFillRemaining(
                hasScrollBody: false,
                child: SongEmptyState(
                    title: 'No se pudo cargar la comunidad',
                    message: 'Intenta nuevamente.',
                    icon: Icons.cloud_off,
                    actionLabel: 'Reintentar',
                    onAction: () => _load(page: 1)))
          else if (_songs.isEmpty)
            const SliverFillRemaining(
                hasScrollBody: false,
                child: SongEmptyState(
                    title: 'Sin resultados',
                    message: 'No encontramos canciones con esa búsqueda.',
                    icon: Icons.search_off))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, index) {
                    final song = _songs[index];
                    final active = widget.activeTrackId == song.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CommunitySongCard(
                        song: song,
                        isActive: active,
                        isPlaying: active && widget.isPlaying,
                        onPlay: () => widget.onPlay(song),
                        onLike: () async {
                          final result =
                              await CommunityService.toggleLike(song.id);
                          if (result != null && mounted) {
                            setState(() {
                              song.isLiked = result.liked;
                              song.likeCount = result.likeCount;
                            });
                          }
                        },
                      ),
                    );
                  },
                  childCount: _songs.length,
                ),
              ),
            ),
          if (_hasNext)
            SliverToBoxAdapter(
              child: Center(
                child: TextButton(
                  onPressed: _loadingMore
                      ? null
                      : () => _load(page: _page + 1, append: true),
                  child: _loadingMore
                      ? const CircularProgressIndicator(
                          strokeWidth: 2, color: Color(0xFFD97745))
                      : const Text('Ver más',
                          style: TextStyle(color: Color(0xFFD97745))),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TagChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFD97745) : const Color(0xFF111827),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  selected ? const Color(0xFFD97745) : const Color(0xFF243244),
            ),
          ),
          child: Text(label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              )),
        ),
      );
}
