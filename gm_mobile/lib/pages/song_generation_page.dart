import 'package:flutter/material.dart';

import 'package:flutter_application_1/components/song_creation_content.dart';
import 'package:flutter_application_1/components/song_creation_mode_selector.dart';
import 'package:flutter_application_1/components/song_generation_settings.dart';
import 'package:flutter_application_1/components/song_generation_summary.dart';
import 'package:flutter_application_1/components/song_generation_history.dart';
import 'package:flutter_application_1/components/song_generation_result_card.dart';
import 'package:flutter_application_1/components/song_style_selector.dart';
import 'package:flutter_application_1/config/song_creation_config.dart';
import 'package:flutter_application_1/models/song_generation.dart';
import 'package:flutter_application_1/services/song_service.dart';
import 'package:flutter_application_1/services/song_generation_poller.dart';
import 'package:flutter_application_1/validators/song_generation_validator.dart';

class SongGenerationPage extends StatefulWidget {
  final VoidCallback? onSongReady;
  final Future<void> Function(String songId, String title)? onPlayGeneratedSong;

  const SongGenerationPage({
    super.key,
    this.onSongReady,
    this.onPlayGeneratedSong,
  });

  @override
  State<SongGenerationPage> createState() => _SongGenerationPageState();
}

class _SongGenerationPageState extends State<SongGenerationPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _promptController = TextEditingController();
  final _lyricsController = TextEditingController();
  final _describedLyricsController = TextEditingController();

  SongCreationMode _mode = SongCreationMode.description;
  Set<String> _selectedTags = {};
  double _duration = SongCreationConfig.defaultDuration;
  SongVocalType _vocalType = SongCreationConfig.defaultVocalType;
  SongLanguage _language = SongCreationConfig.defaultLanguage;
  double _guidanceScale = SongCreationConfig.defaultGuidanceScale;
  int _inferStep = SongCreationConfig.defaultInferStep;
  bool _isSubmitting = false;
  SongGenerationStatus? _generationStatus;
  String? _readySongId;
  String? _readySongTitle;
  List<SongGenerationJob> _history = const [];
  bool _historyLoading = true;
  String? _historyError;
  late final SongGenerationPoller _poller;

  @override
  void initState() {
    super.initState();
    _poller = SongGenerationPoller();
    _loadHistory();
  }

  @override
  void dispose() {
    _poller.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _promptController.dispose();
    _lyricsController.dispose();
    _describedLyricsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        title: const Text('Generar canción'),
        backgroundColor: const Color(0xFF070B14),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          AbsorbPointer(
            absorbing: _isSubmitting,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const Text('Dale forma a tu idea',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                const Text('Configura la canción que quieres crear con IA.',
                    style: TextStyle(color: Color(0xFF94A3B8), height: 1.4)),
                const SizedBox(height: 20),
                _section(
                  title: 'Detalles de tu canción',
                  trailing: SongGenerationSettings(
                    duration: _duration,
                    vocalType: _vocalType,
                    language: _language,
                    guidanceScale: _guidanceScale,
                    inferStep: _inferStep,
                    onDurationChanged: (value) =>
                        setState(() => _duration = value),
                    onVocalTypeChanged: (value) =>
                        setState(() => _vocalType = value),
                    onLanguageChanged: (value) =>
                        setState(() => _language = value),
                    onGuidanceScaleChanged: (value) =>
                        setState(() => _guidanceScale = value),
                    onInferStepChanged: (value) =>
                        setState(() => _inferStep = value),
                    enabled: !_isSubmitting,
                  ),
                  child: Column(
                    children: [
                      _textField(
                          _titleController, 'Título', 'Ej. Ecos de medianoche'),
                      const SizedBox(height: 18),
                      SongCreationModeSelector(
                        value: _mode,
                        onChanged: (value) => setState(() => _mode = value),
                      ),
                      const SizedBox(height: 18),
                      SongCreationContent(
                        mode: _mode,
                        descriptionController: _descriptionController,
                        promptController: _promptController,
                        lyricsController: _lyricsController,
                        describedLyricsController: _describedLyricsController,
                      ),
                      const SizedBox(height: 18),
                      SongStyleSelector(
                        selected: _selectedTags,
                        onChanged: (value) =>
                            setState(() => _selectedTags = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SongGenerationSummary(
                  mode: _mode,
                  duration: _duration,
                  vocalType: _vocalType,
                  language: _language,
                  selectedTags: _selectedTags.toList(),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submitGeneration,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(_isSubmitting ? 'Enviando...' : 'Crear canción'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD97745),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0x995F6875),
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
                if (_isSubmitting || _generationStatus != null) ...[
                  const SizedBox(height: 12),
                  _isSubmitting
                      ? _statusMessageText(
                          'Enviando tu canción...', const Color(0xFFD97745))
                      : _statusMessage(_generationStatus!),
                ],
                if (_readySongId != null) ...[
                  const SizedBox(height: 16),
                  _readySongCard(),
                ],
                const SizedBox(height: 28),
                const Text(
                  'Historial de generaciones',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SongGenerationHistory(
                  jobs: _history,
                  loading: _historyLoading,
                  error: _historyError,
                  onRefresh: _loadHistory,
                  onPlay: widget.onPlayGeneratedSong,
                ),
              ],
            ),
          ),
          if (_isSubmitting)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                minHeight: 3,
                color: Color(0xFFD97745),
                backgroundColor: Color(0xFF334155),
              ),
            ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700))),
            if (trailing != null) trailing,
          ],
        ),
        const SizedBox(height: 24),
        child,
      ],
    );
  }

  Widget _textField(
      TextEditingController controller, String label, String hint) {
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
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            filled: true,
            fillColor: const Color(0xFF0F172A),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD97745)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitGeneration() async {
    final validationError = validateSongGeneration(
      title: _titleController.text,
      mode: _mode,
      description: _descriptionController.text,
      prompt: _promptController.text,
      lyrics: _lyricsController.text,
      describedLyrics: _describedLyricsController.text,
      selectedTags: _selectedTags,
      duration: _duration,
    );
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    final tags = _selectedTags
        .where((tag) => tag.trim().isNotEmpty)
        .map((tag) => tag.trim())
        .join(', ');
    final prompt = _promptController.text.trim();
    final fullPrompt = tags.isEmpty
        ? prompt
        : prompt.isEmpty
            ? tags
            : '$tags, $prompt';
    final description = _descriptionController.text.trim();
    final request = SongGenerationRequest(
      title: _titleController.text.trim(),
      description: _mode == SongCreationMode.description
          ? (tags.isEmpty ? description : '$tags. $description')
          : null,
      prompt: _mode == SongCreationMode.description ? null : fullPrompt,
      lyrics: _mode == SongCreationMode.exactLyrics
          ? _lyricsController.text.trim()
          : null,
      describedLyrics: _mode == SongCreationMode.autoLyrics
          ? _describedLyricsController.text.trim()
          : null,
      audioDuration: _duration,
      vocalType: _vocalType,
      language: _language,
      guidanceScale: _guidanceScale,
      inferStep: _inferStep,
    );

    setState(() => _isSubmitting = true);
    _generationStatus = null;
    try {
      final result = await SongService.generateSong(request);
      if (!mounted) return;
      _generationStatus = result.normalizedStatus;
      switch (result.normalizedStatus) {
        case SongGenerationStatus.noCredits:
          _showMessage(
              'No tienes créditos suficientes para crear esta canción.');
        case SongGenerationStatus.ready:
          _setReadySong(result.songId, request.title);
          _showMessage('¡Tu canción está lista!');
        case SongGenerationStatus.error:
          _showMessage('La generación de la canción falló.');
        case SongGenerationStatus.queued:
        case SongGenerationStatus.processing:
          _showMessage('La canción se envió a procesamiento.');
          _poller.start(
            jobId: result.jobId,
            onStatus: _handleGenerationStatus,
            onError: _handlePollingError,
          );
      }
    } on SongServiceException catch (error) {
      if (!mounted) return;
      _showMessage(_messageForStatus(error.statusCode));
    } catch (_) {
      if (!mounted) return;
      _showMessage(
          'No se pudo conectar con el servicio. Inténtalo nuevamente.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleGenerationStatus(SongGenerationJob job) {
    if (!mounted) return;
    setState(() {
      _generationStatus = job.normalizedStatus;
      _history = _replaceHistoryJob(job);
    });
    if (job.normalizedStatus == SongGenerationStatus.ready) {
      _setReadySong(
          job.songId, job.songTitle.isNotEmpty ? job.songTitle : job.title);
      _showMessage('¡Tu canción está lista!');
    } else if (job.normalizedStatus == SongGenerationStatus.noCredits) {
      _showMessage('No tienes créditos suficientes para crear esta canción.');
    } else if (job.normalizedStatus == SongGenerationStatus.error) {
      _showMessage('La generación de la canción falló.');
    }
  }

  Future<void> _loadHistory() async {
    if (mounted) {
      setState(() {
        _historyLoading = true;
        _historyError = null;
      });
    }
    try {
      final jobs = await SongService.getGenerationJobs();
      if (!mounted) return;
      setState(() {
        _history = jobs;
        _historyLoading = false;
      });
      _recoverActiveJob(jobs);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _historyLoading = false;
        _historyError = 'No se pudo cargar el historial de generaciones.';
      });
    }
  }

  void _recoverActiveJob(List<SongGenerationJob> jobs) {
    if (_poller.isPolling || _isSubmitting) return;
    final active = jobs.cast<SongGenerationJob?>().firstWhere(
          (job) =>
              job != null &&
              (job.normalizedStatus == SongGenerationStatus.queued ||
                  job.normalizedStatus == SongGenerationStatus.processing),
          orElse: () => null,
        );
    if (active == null) return;
    if (_titleController.text.trim().isEmpty &&
        active.title.trim().isNotEmpty) {
      _titleController.text = active.title;
    }
    setState(() => _generationStatus = active.normalizedStatus);
    _poller.start(
      jobId: active.id,
      onStatus: _handleGenerationStatus,
      onError: _handlePollingError,
    );
  }

  List<SongGenerationJob> _replaceHistoryJob(SongGenerationJob job) {
    final exists = _history.any((item) => item.id == job.id);
    if (!exists) return [job, ..._history];
    return _history.map((item) => item.id == job.id ? job : item).toList();
  }

  void _setReadySong(String? songId, String title) {
    if (songId == null || songId.trim().isEmpty) return;
    setState(() {
      _readySongId = songId;
      _readySongTitle = title;
    });
    widget.onSongReady?.call();
  }

  Widget _readySongCard() {
    final title = _readySongTitle ?? 'Tu canción';
    return SongGenerationResultCard(
      title: title,
      onPlay: widget.onPlayGeneratedSong == null
          ? null
          : () => widget.onPlayGeneratedSong!(_readySongId!, title),
      onNewSong: _resetForm,
    );
  }

  void _resetForm() {
    _poller.cancel();
    _titleController.clear();
    _descriptionController.clear();
    _promptController.clear();
    _lyricsController.clear();
    _describedLyricsController.clear();
    setState(() {
      _generationStatus = null;
      _readySongId = null;
      _readySongTitle = null;
      _mode = SongCreationMode.description;
      _selectedTags = {};
      _duration = SongCreationConfig.defaultDuration;
      _vocalType = SongCreationConfig.defaultVocalType;
      _language = SongCreationConfig.defaultLanguage;
      _guidanceScale = SongCreationConfig.defaultGuidanceScale;
      _inferStep = SongCreationConfig.defaultInferStep;
    });
    _loadHistory();
  }

  void _handlePollingError(Object _) {
    if (!mounted) return;
    _poller.cancel();
    _showMessage('No se pudo consultar el estado de la generación.');
  }

  Widget _statusMessage(SongGenerationStatus status) {
    final (label, color) = switch (status) {
      SongGenerationStatus.queued => (
          'En cola. Preparando tu canción...',
          const Color(0xFFF59E0B)
        ),
      SongGenerationStatus.processing => (
          'Procesando tu canción...',
          const Color(0xFF38BDF8)
        ),
      SongGenerationStatus.ready => (
          'Tu canción está lista.',
          const Color(0xFF4ADE80)
        ),
      SongGenerationStatus.noCredits => (
          'No tienes créditos suficientes.',
          const Color(0xFFF87171)
        ),
      SongGenerationStatus.error => (
          'La generación falló.',
          const Color(0xFFF87171)
        ),
    };
    return _statusMessageText(label, color);
  }

  Widget _statusMessageText(String label, Color color) {
    return Row(
      children: [
        Icon(Icons.circle, size: 9, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: color, fontSize: 13),
          ),
        ),
      ],
    );
  }

  String _messageForStatus(int statusCode) => switch (statusCode) {
        400 => 'Revisa los datos de la canción e inténtalo nuevamente.',
        401 => 'Tu sesión expiró. Inicia sesión nuevamente.',
        402 => 'No tienes créditos suficientes para crear esta canción.',
        500 => 'El servicio no pudo crear la canción. Inténtalo más tarde.',
        _ => 'No se pudo crear la canción. Inténtalo nuevamente.',
      };

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
