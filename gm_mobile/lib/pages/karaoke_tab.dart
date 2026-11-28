import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/karaoke.dart';
import 'package:flutter_application_1/models/karaoke_status.dart';
import 'package:flutter_application_1/services/karaoke_service.dart';

class KaraokeTab extends StatefulWidget {
  final Future<void> Function(KaraokeLibraryItem item)? onPlayKaraoke;

  const KaraokeTab({super.key, this.onPlayKaraoke});

  @override
  State<KaraokeTab> createState() => _KaraokeTabState();
}

enum _KaraokeFilter { all, ready, processing, failed }

class _KaraokeTabState extends State<KaraokeTab> {
  List<KaraokeCatalogSong> _catalog = [];
  List<KaraokeLibraryItem> _library = [];
  final Set<String> _generating = {};
  final Set<String> _pollingIds = {};
  Timer? _pollTimer;
  bool _pollInFlight = false;
  bool _loading = true;
  String? _error;
  _KaraokeFilter _filter = _KaraokeFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final results = await Future.wait([
        KaraokeService.getCatalog(),
        KaraokeService.getLibrary(),
      ]);
      if (!mounted) return;
      setState(() {
        _catalog = results[0] as List<KaraokeCatalogSong>;
        _library = results[1] as List<KaraokeLibraryItem>;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No se pudo cargar Karaoke.';
        });
      }
    }
  }

  Future<void> _generate(KaraokeCatalogSong song) async {
    if (_generating.contains(song.songId)) return;
    final confirmed = await _confirmGeneration(song);
    if (!confirmed || !mounted || _generating.contains(song.songId)) return;
    setState(() => _generating.add(song.songId));
    try {
      final result = await KaraokeService.generate(song.songId);
      if (!mounted) return;
      if (result == null) {
        _message(
            'No se pudo iniciar el Karaoke. Revisa tus créditos o inténtalo nuevamente.');
        return;
      }
      _message(result.alreadyOwned
          ? 'Este Karaoke ya está en tu biblioteca.'
          : 'Karaoke iniciado. Te avisaremos cuando esté listo.');
      await _load();
      if (result.status != 'ready') _startPolling(result.karaokeId);
    } finally {
      if (mounted) setState(() => _generating.remove(song.songId));
    }
  }

  Future<bool> _confirmGeneration(KaraokeCatalogSong song) async {
    final shouldGenerate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF172033),
        title: const Text('Generar Karaoke',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Se utilizarán 2 créditos para preparar "${song.title}". ¿Quieres continuar?',
          style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD97745)),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    return shouldGenerate == true;
  }

  Future<void> _retryLibraryItem(KaraokeLibraryItem item) {
    return _generate(KaraokeCatalogSong(
      songId: item.songId,
      title: item.title,
      duration: 0,
      thumbnailUrl: item.thumbnailUrl,
      hasLyrics: false,
      karaokeStatus: 'failed',
    ));
  }

  Future<void> _showProgress(KaraokeLibraryItem item) async {
    if (_pollingIds.contains(item.karaokeId)) {
      await _pollStatuses();
      return;
    }
    _message('Consultando el estado del Karaoke...');
    _startPolling(item.karaokeId);
  }

  void _startPolling(String karaokeId) {
    _pollingIds.add(karaokeId);
    _pollTimer ??=
        Timer.periodic(const Duration(seconds: 5), (_) => _pollStatuses());
    _pollStatuses();
  }

  Future<void> _pollStatuses() async {
    if (_pollInFlight || _pollingIds.isEmpty || !mounted) return;
    _pollInFlight = true;
    try {
      final ids = List<String>.from(_pollingIds);
      for (final karaokeId in ids) {
        final response = await KaraokeService.getStatus(karaokeId);
        if (!mounted || response == null) continue;
        final status = '${response['status'] ?? ''}';
        final index =
            _library.indexWhere((item) => item.karaokeId == karaokeId);
        if (index >= 0 && _library[index].status != status) {
          setState(() {
            _library[index] = _library[index].copyWith(status: status);
          });
        }
        final normalized = KaraokeStatusInfo.fromApi(status);
        if (normalized == KaraokeStatus.ready ||
            normalized == KaraokeStatus.failed) {
          _pollingIds.remove(karaokeId);
          _message(normalized == KaraokeStatus.ready
              ? 'Tu Karaoke ya está listo para cantar.'
              : 'El Karaoke no pudo procesarse. Puedes reintentarlo.');
        }
      }
    } finally {
      _pollInFlight = false;
      if (_pollingIds.isEmpty) {
        _pollTimer?.cancel();
        _pollTimer = null;
      }
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  bool _matches(KaraokeStatus status) {
    return switch (_filter) {
      _KaraokeFilter.all => true,
      _KaraokeFilter.ready => status == KaraokeStatus.ready,
      _KaraokeFilter.processing =>
        status == KaraokeStatus.queued || status == KaraokeStatus.processing,
      _KaraokeFilter.failed => status == KaraokeStatus.failed,
    };
  }

  List<KaraokeLibraryItem> get _visibleLibrary =>
      _library.where((item) => _matches(item.karaokeStatus)).toList();

  List<KaraokeCatalogSong> get _visibleCatalog =>
      _catalog.where((song) => _matches(song.status)).toList();

  int get _readyCount => _library
      .where((item) => item.karaokeStatus == KaraokeStatus.ready)
      .length;

  int get _processingCount => _library
      .where((item) =>
          item.karaokeStatus == KaraokeStatus.queued ||
          item.karaokeStatus == KaraokeStatus.processing)
      .length;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: const Color(0xFFD97745),
      backgroundColor: const Color(0xFF0F172A),
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          const Text('Karaoke',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          const Text('Convierte tus canciones en una experiencia para cantar.',
              style: TextStyle(color: Color(0xFF94A3B8), height: 1.4)),
          const SizedBox(height: 18),
          _SummaryPanel(
              readyCount: _readyCount, processingCount: _processingCount),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _Notice(text: _error!),
          ],
          const SizedBox(height: 24),
          _FilterBar(
            selected: _filter,
            onChanged: (value) => setState(() => _filter = value),
          ),
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Mi biblioteca'),
          const SizedBox(height: 10),
          if (_loading)
            const _LoadingRow()
          else if (_visibleLibrary.isEmpty)
            _Notice(
                text: _library.isEmpty
                    ? 'Todavía no tienes Karaokes. Elige una canción del catálogo para comenzar.'
                    : 'No hay Karaokes con este filtro.')
          else
            ..._visibleLibrary.map(_libraryCard),
          const SizedBox(height: 26),
          const _SectionTitle(title: 'Catálogo disponible'),
          const SizedBox(height: 10),
          if (_loading)
            const _LoadingRow()
          else if (_visibleCatalog.isEmpty)
            const _Notice(text: 'No hay canciones disponibles para Karaoke.')
          else
            ..._visibleCatalog.map(_catalogCard),
        ],
      ),
    );
  }

  Widget _libraryCard(KaraokeLibraryItem item) => _KaraokeCard(
        title: item.title,
        thumbnailUrl: item.thumbnailUrl ?? 'asset:assets/Album-Cover.png',
        status: KaraokeStatusInfo.libraryLabel(item.karaokeStatus),
        statusColor: _statusColor(item.karaokeStatus),
        actionLabel: KaraokeStatusInfo.actionLabel(item.karaokeStatus),
        actionIcon: item.karaokeStatus == KaraokeStatus.ready
            ? Icons.play_arrow_rounded
            : item.karaokeStatus == KaraokeStatus.failed
                ? Icons.refresh
                : Icons.visibility_outlined,
        onAction: item.karaokeStatus == KaraokeStatus.failed
            ? () => _retryLibraryItem(item)
            : item.karaokeStatus == KaraokeStatus.queued ||
                    item.karaokeStatus == KaraokeStatus.processing
                ? () => _showProgress(item)
                : item.karaokeStatus == KaraokeStatus.ready
                    ? (widget.onPlayKaraoke == null
                        ? null
                        : () => widget.onPlayKaraoke!(item))
                    : null,
      );

  Widget _catalogCard(KaraokeCatalogSong song) {
    final busy = _generating.contains(song.songId);
    final status = song.status;
    final owned = status == KaraokeStatus.ready;
    final pending =
        status == KaraokeStatus.queued || status == KaraokeStatus.processing;
    return _KaraokeCard(
      title: song.title,
      thumbnailUrl: song.thumbnailUrl ?? 'asset:assets/Album-Cover.png',
      status: status == KaraokeStatus.none
          ? '${KaraokeStatusInfo.catalogLabel(status)} · ${song.hasLyrics ? 'Letra disponible' : 'Instrumental'}'
          : KaraokeStatusInfo.catalogLabel(status),
      statusColor: status == KaraokeStatus.none
          ? const Color(0xFF94A3B8)
          : _statusColor(status),
      actionLabel: KaraokeStatusInfo.actionLabel(status),
      actionIcon: owned
          ? Icons.play_arrow_rounded
          : pending
              ? Icons.visibility_outlined
              : Icons.mic_none,
      onAction: status == KaraokeStatus.none || status == KaraokeStatus.failed
          ? (busy ? null : () => _generate(song))
          : null,
      actionLoading: busy,
    );
  }

  Color _statusColor(KaraokeStatus status) => status == KaraokeStatus.ready
      ? const Color(0xFF4ADE80)
      : status == KaraokeStatus.failed
          ? const Color(0xFFFB7185)
          : const Color(0xFFFBBF24);
}

class _KaraokeCard extends StatelessWidget {
  final String title;
  final String? thumbnailUrl;
  final String status;
  final Color statusColor;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;
  final bool actionLoading;

  const _KaraokeCard(
      {required this.title,
      this.thumbnailUrl,
      required this.status,
      required this.statusColor,
      required this.actionLabel,
      required this.actionIcon,
      required this.onAction,
      this.actionLoading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E293B))),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: thumbnailUrl == null
              ? Container(
                  width: 58,
                  height: 58,
                  color: const Color(0xFF1E293B),
                  child: const Icon(Icons.mic_none, color: Color(0xFFD97745)),
                )
              : thumbnailUrl!.startsWith('asset:')
                  ? Image.asset(
                      thumbnailUrl!.substring(6),
                      width: 58,
                      height: 58,
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      thumbnailUrl!,
                      width: 58,
                      height: 58,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 58,
                        height: 58,
                        color: const Color(0xFF1E293B),
                        child: const Icon(Icons.mic_none,
                            color: Color(0xFFD97745)),
                      ),
                    ),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(status,
              style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600))
        ])),
        const SizedBox(width: 8),
        SizedBox(
          height: 36,
          child: OutlinedButton.icon(
            onPressed: onAction,
            icon: actionLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFFD97745)))
                : Icon(actionIcon, size: 17),
            label: Text(actionLabel),
            style: OutlinedButton.styleFrom(
              foregroundColor: onAction == null
                  ? const Color(0xFF64748B)
                  : const Color(0xFFD97745),
              side: BorderSide(
                  color: onAction == null
                      ? const Color(0xFF334155)
                      : const Color(0x66D97745)),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              textStyle:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ]),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  final int readyCount;
  final int processingCount;

  const _SummaryPanel(
      {required this.readyCount, required this.processingCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1C2638), Color(0xFF111827)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF263449)),
      ),
      child: Row(children: [
        const Icon(Icons.mic_external_on_outlined,
            color: Color(0xFFD97745), size: 28),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tu espacio de Karaoke',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('$readyCount listos · $processingCount en proceso',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        ])),
      ]),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final _KaraokeFilter selected;
  final ValueChanged<_KaraokeFilter> onChanged;

  const _FilterBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _filter('Todos', _KaraokeFilter.all),
        _filter('Listos', _KaraokeFilter.ready),
        _filter('En proceso', _KaraokeFilter.processing),
        _filter('Fallidos', _KaraokeFilter.failed),
      ]),
    );
  }

  Widget _filter(String label, _KaraokeFilter value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected == value,
        onSelected: (_) => onChanged(value),
        selectedColor: const Color(0xFFD97745),
        backgroundColor: const Color(0xFF111827),
        side: const BorderSide(color: Color(0xFF334155)),
        labelStyle: TextStyle(
            color: selected == value ? Colors.white : const Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(
          color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700));
}

class _Notice extends StatelessWidget {
  final String text;
  const _Notice({required this.text});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14)),
      child: Text(text,
          style: const TextStyle(color: Color(0xFF94A3B8), height: 1.35)));
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();
  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child:
          Center(child: CircularProgressIndicator(color: Color(0xFFD97745))));
}
