import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/components/humming_audio_picker.dart';
import 'package:flutter_application_1/components/humming_audio_preview.dart';
import 'package:flutter_application_1/components/humming_history.dart';
import 'package:flutter_application_1/components/humming_page_header.dart';
import 'package:flutter_application_1/components/humming_progress_card.dart';
import 'package:flutter_application_1/components/humming_recorder.dart';
import 'package:flutter_application_1/components/humming_result_card.dart';
import 'package:flutter_application_1/components/humming_source_selector.dart';
import 'package:flutter_application_1/config/humming_config.dart';
import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/models/global_player_state.dart';
import 'package:flutter_application_1/components/global_mini_player.dart';
import 'package:flutter_application_1/services/humming_service.dart';
import 'package:flutter_application_1/services/humming_poller.dart';

class HummingPage extends StatefulWidget {
  final Future<void> Function(String jobId, HummingVersion version)?
      onPlayVersion;
  final Future<void> Function(String songId, String title)? onPlaySavedSong;
  final VoidCallback? onSongSaved;
  final ValueListenable<GlobalPlayerState>? playerState;
  final VoidCallback? onClosePlayer;
  final VoidCallback? onPlayActiveTrack;

  const HummingPage({
    super.key,
    this.onPlayVersion,
    this.onPlaySavedSong,
    this.onSongSaved,
    this.playerState,
    this.onClosePlayer,
    this.onPlayActiveTrack,
  });

  @override
  State<HummingPage> createState() => _HummingPageState();
}

class _HummingPageState extends State<HummingPage> {
  bool _recordMode = true;
  String? _audioPath;
  String? _audioName;
  Duration? _audioDuration;
  bool _audioIsTemporaryRecording = false;
  String? _error;
  HummingJob? _submittedJob;
  List<HummingJob> _history = const [];
  bool _historyLoading = true;
  String? _historyError;
  bool _isSubmitting = false;
  late final HummingPoller _poller;
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _poller = HummingPoller();
    _loadHistory();
  }

  @override
  void dispose() {
    _deleteSelectedTemporaryFile();
    _poller.dispose();
    _titleController.dispose();
    super.dispose();
  }

  bool get _isAudioValid =>
      _audioPath != null && _audioDuration != null && _error == null;

  void _selectSource(bool recordMode) {
    if (_recordMode == recordMode || _isSubmitting) return;
    _deleteSelectedTemporaryFile();
    setState(() {
      _recordMode = recordMode;
      _audioPath = null;
      _audioName = null;
      _audioDuration = null;
      _audioIsTemporaryRecording = false;
      _error = null;
    });
  }

  void _handleRecording(String path) {
    _deleteSelectedTemporaryFile();
    setState(() {
      _audioPath = path;
      _audioName = 'Mi grabación';
      _audioDuration = null;
      _audioIsTemporaryRecording = true;
      _error = null;
    });
  }

  void _handlePickedFile(PlatformFile file) {
    final path = file.path;
    if (path == null || path.isEmpty) {
      _showError('No se pudo acceder al archivo seleccionado.');
      return;
    }
    _deleteSelectedTemporaryFile();
    setState(() {
      _audioPath = path;
      _audioName = file.name;
      _audioDuration = null;
      _audioIsTemporaryRecording = false;
      _error = null;
    });
  }

  void _removeAudio() {
    if (_isSubmitting) return;
    _deleteSelectedTemporaryFile();
    setState(() {
      _audioPath = null;
      _audioName = null;
      _audioDuration = null;
      _audioIsTemporaryRecording = false;
      _error = null;
    });
  }

  void _deleteSelectedTemporaryFile() {
    final path = _audioPath;
    if (_audioIsTemporaryRecording && path != null) {
      File(path).delete().ignore();
    }
  }

  void _showError(String message) {
    setState(() => _error = message);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showPendingGeneration() {
    if (_isSubmitting) return;
    if (!_isAudioValid) {
      _showError(_audioPath == null
          ? HummingConfig.missingAudioMessage
          : HummingConfig.invalidAudioMessage);
      return;
    }
    _confirmAndSubmit();
  }

  Future<void> _confirmAndSubmit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        title:
            const Text('Crear melodías', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Se utilizará 1 crédito para convertir tu tarareo en una canción. ¿Deseas continuar?',
          style: TextStyle(color: Color(0xFFCBD5E1)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD97745),
            ),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _isSubmitting) return;
    await _submitHumming();
  }

  Future<void> _submitHumming() async {
    final path = _audioPath;
    if (path == null) return;
    final isTemporaryRecording = _audioIsTemporaryRecording;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final job = await HummingService.uploadHumming(
        filePath: path,
        title: _titleController.text,
      );
      if (!mounted) return;
      await _cleanSubmittedAudio(path, isTemporaryRecording);
      _titleController.clear();
      setState(() {
        _submittedJob = job;
        _history = _replaceHistoryJob(job);
        _audioPath = null;
        _audioName = null;
        _audioDuration = null;
        _audioIsTemporaryRecording = false;
        _isSubmitting = false;
      });
      _startPolling(job);
      _showMessage('Tu tarareo fue enviado a procesamiento.');
    } on HummingServiceException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError(HummingConfig.errorMessage(statusCode: error.statusCode));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError('No se pudo conectar con el servicio de tarareo.');
    }
  }

  Future<void> _cleanSubmittedAudio(
    String path,
    bool isTemporaryRecording,
  ) async {
    if (!isTemporaryRecording) return;
    try {
      await File(path).delete();
    } catch (_) {}
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadHistory() async {
    if (mounted) {
      setState(() {
        _historyLoading = true;
        _historyError = null;
      });
    }
    try {
      final jobs = await HummingService.getJobs();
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
        _historyError = 'No se pudo cargar el historial.';
      });
    }
  }

  void _recoverActiveJob(List<HummingJob> jobs) {
    if (_poller.isPolling || _isSubmitting) return;
    HummingJob? active;
    for (final job in jobs) {
      if (job.isActive) {
        active = job;
        break;
      }
    }
    if (active == null) return;
    setState(() => _submittedJob = active);
    _startPolling(active);
  }

  List<HummingJob> _replaceHistoryJob(HummingJob job) {
    final exists = _history.any((item) => item.id == job.id);
    if (!exists) return [job, ..._history];
    return _history.map((item) => item.id == job.id ? job : item).toList();
  }

  void _startPolling(HummingJob job) {
    if (!job.isActive || _poller.isPolling) return;
    _poller.start(
      jobId: job.id,
      onStatus: _handleJobStatus,
      onError: _handlePollingError,
    );
  }

  void _handleJobStatus(HummingJob job) {
    if (!mounted) return;
    setState(() {
      _submittedJob = job;
      _history = _replaceHistoryJob(job);
    });
    if (!job.isActive) {
      _showMessage(job.normalizedStatus == HummingStatus.completed
          ? 'Tu tarareo terminó de procesarse.'
          : 'No se pudo procesar tu tarareo.');
    }
  }

  void _handlePollingError(Object _) {
    if (!mounted) return;
    _poller.cancel();
    _showError('No se pudo consultar el estado del tarareo.');
  }

  Future<HummingChooseResult?> _saveVersion(int versionNumber) async {
    final job = _submittedJob;
    if (job == null) return null;
    try {
      final result = await HummingService.chooseVersion(
        job.id,
        version: versionNumber,
        title: _titleController.text,
      );
      if (!mounted) return null;
      _showMessage('La canción se guardó en tu biblioteca.');
      _loadHistory();
      return result;
    } on HummingServiceException catch (error) {
      if (mounted) {
        _showError(HummingConfig.errorMessage(statusCode: error.statusCode));
      }
      return null;
    } catch (_) {
      if (mounted) _showError('No se pudo guardar la canción.');
      return null;
    }
  }

  Future<void> _playVersion(
    HummingVersion version,
    HummingChooseResult? savedSong,
  ) {
    if (savedSong != null && widget.onPlaySavedSong != null) {
      return widget.onPlaySavedSong!(savedSong.songId, savedSong.title);
    }
    if (widget.onPlayVersion != null && _submittedJob != null) {
      return widget.onPlayVersion!(_submittedJob!.id, version);
    }
    return Future<void>.value();
  }

  void _openHistoryJob(HummingJob job) {
    setState(() => _submittedJob = job);
    _startPolling(job);
  }

  Future<void> _playHistoryVersion(
    HummingJob job,
    HummingVersion version,
  ) {
    if (job.songId != null && job.chosenVersion == version.number) {
      return widget.onPlaySavedSong?.call(
            job.songId!,
            job.title.trim().isEmpty ? 'Tarareo' : job.title,
          ) ??
          Future<void>.value();
    }
    return widget.onPlayVersion?.call(job.id, version) ?? Future<void>.value();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        title: const Text('Tarareo'),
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
                const HummingPageHeader(),
                _sectionLabel('Fuente de audio'),
                _section(
                  child: Column(
                    children: [
                      HummingSourceSelector(
                        recordMode: _recordMode,
                        onChanged: _selectSource,
                        disabled: _isSubmitting,
                      ),
                      const SizedBox(height: 14),
                      if (_recordMode)
                        HummingRecorder(
                          onRecordingReady: _handleRecording,
                          onError: _showError,
                          disabled: _isSubmitting,
                        )
                      else
                        HummingAudioPicker(
                          onAudioSelected: _handlePickedFile,
                          onError: _showError,
                          disabled: _isSubmitting,
                        ),
                      if (_audioPath != null) ...[
                        const SizedBox(height: 14),
                        HummingAudioPreview(
                          filePath: _audioPath!,
                          fileName: _audioName,
                          onRemove: _isSubmitting ? null : _removeAudio,
                          onDurationChanged: (duration) =>
                              setState(() => _audioDuration = duration),
                          onValidationError: _showError,
                        ),
                      ] else ...[
                        const SizedBox(height: 14),
                        _emptyAudioState(),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _sectionLabel('Revisión y creación'),
                _section(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Título (opcional)',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        enabled: !_isSubmitting,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Ej. Mi nueva melodía',
                          hintStyle: const TextStyle(color: Color(0xFF64748B)),
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF334155)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.bolt,
                              color: Color(0xFFF59E0B), size: 19),
                          const SizedBox(width: 7),
                          Text(
                            'Costo: ${HummingConfig.creditCost} crédito',
                            style: const TextStyle(color: Color(0xFFFCD34D)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _showPendingGeneration,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                      _isSubmitting ? 'Subiendo audio...' : 'Crear melodías'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD97745),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0x995F6875),
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
                if (_submittedJob != null) ...[
                  const SizedBox(height: 12),
                  _sectionLabel('Estado'),
                  HummingProgressCard(job: _submittedJob!),
                ],
                if (_submittedJob?.normalizedStatus ==
                    HummingStatus.completed) ...[
                  const SizedBox(height: 14),
                  _sectionLabel('Resultado'),
                  _buildResultCard(_submittedJob!),
                ],
                const SizedBox(height: 22),
                _sectionLabel('Historial de tarareos'),
                const SizedBox(height: 10),
                _buildHistory(),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFF87171))),
                ],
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
          if (widget.playerState != null && widget.onClosePlayer != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder<GlobalPlayerState>(
                valueListenable: widget.playerState!,
                builder: (context, state, _) {
                  if (state.track == null) return const SizedBox.shrink();
                  return GlobalMiniPlayer(
                    state: state,
                    onPlayPause: widget.onPlayActiveTrack ?? () {},
                    onClose: widget.onClosePlayer!,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFE2E8F0),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildResultCard(HummingJob job) {
    return _withPlayerState(
      (state) => HummingResultCard(
        job: job,
        onPlay: widget.onPlayVersion == null && widget.onPlaySavedSong == null
            ? null
            : _playVersion,
        onSave: _saveVersion,
        onSaved: (_) => widget.onSongSaved?.call(),
        activeTrackId: state?.track?.id,
        isPlaying: state?.isPlaying ?? false,
        isLoading: state?.isLoading ?? false,
      ),
    );
  }

  Widget _buildHistory() {
    return _withPlayerState(
      (state) => HummingHistory(
        jobs: _history,
        loading: _historyLoading,
        error: _historyError,
        onRefresh: _loadHistory,
        onOpenResult: _openHistoryJob,
        onPlay: _playHistoryVersion,
        selectedJobId: _submittedJob?.id,
        activeTrackId: state?.track?.id,
        isPlaying: state?.isPlaying ?? false,
        isLoading: state?.isLoading ?? false,
      ),
    );
  }

  Widget _withPlayerState(Widget Function(GlobalPlayerState?) builder) {
    final listenable = widget.playerState;
    if (listenable == null) return builder(null);
    return ValueListenableBuilder<GlobalPlayerState>(
      valueListenable: listenable,
      builder: (context, state, _) => builder(state),
    );
  }

  Widget _emptyAudioState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: const Column(
        children: [
          Icon(Icons.graphic_eq, color: Color(0xFF64748B), size: 30),
          SizedBox(height: 8),
          Text(
            'Aún no has seleccionado un audio',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _section({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: child,
    );
  }
}
