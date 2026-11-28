import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_application_1/components/faceswap_media_picker.dart';
import 'package:flutter_application_1/components/faceswap_target_picker.dart';
import 'package:flutter_application_1/components/faceswap_template_grid.dart';
import 'package:flutter_application_1/models/faceswap.dart';
import 'package:flutter_application_1/models/faceswap_job.dart';
import 'package:flutter_application_1/services/faceswap_service.dart';

class FaceSwapPage extends StatefulWidget {
  const FaceSwapPage({super.key});

  @override
  State<FaceSwapPage> createState() => _FaceSwapPageState();
}

class _FaceSwapPageState extends State<FaceSwapPage> {
  List<FaceSwapTemplate> _templates = [];
  XFile? _photo;
  XFile? _video;
  String? _templateId;
  bool _useOwnVideo = false;
  bool _consent = false;
  bool _loadingTemplates = true;
  bool _submitting = false;
  FaceTarget? _target;
  FaceSwapJob? _activeJob;
  List<FaceSwapJob> _jobs = [];
  FaceSwapJob? _resultJob;
  VideoPlayerController? _resultController;
  String? _resultUrl;
  bool _loadingResult = false;
  bool _downloading = false;
  Timer? _pollTimer;
  bool _pollInFlight = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
    _loadActiveJob();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _resultController?.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await FaceSwapService.getTemplates();
      if (!mounted) return;
      setState(() {
        _templates = templates;
        _loadingTemplates = false;
        if (templates.isNotEmpty) _templateId = templates.first.id;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadingTemplates = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _loadActiveJob() async {
    try {
      final jobs = await FaceSwapService.getJobs();
      if (mounted) setState(() => _jobs = jobs);
      final active = jobs
          .where((job) => job.status == 'queued' || job.status == 'processing')
          .firstOrNull;
      if (!mounted || active == null) return;
      setState(() => _activeJob = active);
      _startPolling(active.id);
    } catch (_) {
      // El historial no bloquea la creación; el backend validará el job activo.
    }
  }

  FaceSwapTemplate? get _selectedTemplate =>
      _templates.cast<FaceSwapTemplate?>().firstWhere(
            (template) => template?.id == _templateId,
            orElse: () => null,
          );

  String? get _templatePreviewUrl =>
      _useOwnVideo ? null : _selectedTemplate?.previewUrl;

  bool get _hasActiveJob =>
      _activeJob?.status == 'queued' || _activeJob?.status == 'processing';

  bool get _canSubmit =>
      _photo != null &&
      _consent &&
      (_useOwnVideo ? _video != null : _selectedTemplate != null) &&
      !_hasActiveJob;

  String? get _missingMessage {
    if (_photo == null) return 'Selecciona una foto para comenzar.';
    if (!_useOwnVideo && _selectedTemplate == null) {
      return 'Elige una plantilla de video.';
    }
    if (_useOwnVideo && _video == null) return 'Selecciona un video propio.';
    if (!_consent) return 'Confirma que tienes permiso para usar la foto.';
    return null;
  }

  Future<void> _submit() async {
    if (!_canSubmit || _submitting) return;
    if (_hasActiveJob) {
      setState(() =>
          _error = 'Ya tienes un video en proceso. Espera a que termine.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final confirmed = await _confirmCredits();
    if (!confirmed || !mounted) {
      if (mounted) setState(() => _submitting = false);
      return;
    }
    try {
      final job = await FaceSwapService.createJob(
        photo: _photo!,
        consent: _consent,
        templateId: _useOwnVideo ? null : _templateId,
        video: _useOwnVideo ? _video : null,
        target: _target,
      );
      if (!mounted) return;
      setState(() => _activeJob = job);
      _startPolling(job.id);
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF172033),
          title: const Text('Video en proceso',
              style: TextStyle(color: Colors.white)),
          content: Text(
              'Tu solicitud quedó ${FaceSwapContract.statusLabel(job.normalizedStatus ?? FaceSwapStatus.queued).toLowerCase()}. Te avisaremos cuando termine.',
              style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.4)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Entendido'))
          ],
        ),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<bool> _confirmCredits() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF172033),
        title: const Text('Confirmar generación',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Se utilizarán 3 créditos para procesar este video. ¿Quieres continuar?',
          style: TextStyle(color: Color(0xFFCBD5E1), height: 1.4),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFD97745)),
              child: const Text('Generar')),
        ],
      ),
    );
    return confirmed == true;
  }

  void _startPolling(String jobId) {
    _pollTimer?.cancel();
    _pollTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => _pollJob(jobId));
    _pollJob(jobId);
  }

  Future<void> _pollJob(String jobId) async {
    if (_pollInFlight || !mounted) return;
    _pollInFlight = true;
    try {
      final job = await FaceSwapService.getJob(jobId);
      if (!mounted) return;
      setState(() => _activeJob = job);
      _jobs = [
        for (final item in _jobs)
          if (item.id == job.id) job else item,
        if (!_jobs.any((item) => item.id == job.id)) job,
      ];
      if (job.status == 'completed' || job.status == 'failed') {
        _pollTimer?.cancel();
        _pollTimer = null;
        _showMessage(job.status == 'completed'
            ? 'Tu video ya está listo.'
            : 'El procesamiento falló. Puedes intentarlo nuevamente.');
        _loadHistory();
      }
    } catch (error) {
      // Un fallo temporal no cancela el polling; se reintentará en el siguiente ciclo.
    } finally {
      _pollInFlight = false;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadHistory() async {
    try {
      final jobs = await FaceSwapService.getJobs();
      if (mounted) setState(() => _jobs = jobs);
    } catch (_) {}
  }

  Future<void> _showResult(FaceSwapJob job) async {
    if (job.status != 'completed' || !job.hasResult) return;
    setState(() => _loadingResult = true);
    try {
      final result = await FaceSwapService.getResultUrl(job.id);
      final controller =
          VideoPlayerController.networkUrl(Uri.parse(result.url));
      await controller.initialize();
      controller.setLooping(false);
      await _resultController?.dispose();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _resultJob = job;
        _resultUrl = result.url;
        _resultController = controller;
        _loadingResult = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _loadingResult = false);
        _showMessage('No se pudo cargar el video resultante.');
      }
    }
  }

  Future<File?> _downloadResult({bool notify = true}) async {
    if (_resultUrl == null || _resultJob == null || _downloading) return null;
    setState(() => _downloading = true);
    try {
      final response = await http.get(Uri.parse(_resultUrl!));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception();
      }
      final directory = await getApplicationDocumentsDirectory();
      final safeId = _resultJob!.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final file = File('${directory.path}/faceswap_$safeId.mp4');
      await file.writeAsBytes(response.bodyBytes, flush: true);
      if (notify && mounted) {
        _showMessage('Video guardado en el almacenamiento de la aplicación.');
      }
      return file;
    } catch (_) {
      if (notify && mounted) _showMessage('No se pudo descargar el video.');
      return null;
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _shareResult() async {
    final file = await _downloadResult(notify: false);
    if (file == null) {
      if (mounted) _showMessage('No se pudo preparar el video para compartir.');
      return;
    }
    await Share.shareXFiles([XFile(file.path)],
        text: 'Video creado con MusicAI');
  }

  Future<void> _retryJob(FaceSwapJob job) async {
    if (job.sourceType == 'template' && job.template != null) {
      setState(() {
        _useOwnVideo = false;
        _templateId = job.template!.id;
        _target = null;
      });
      if (_photo == null || !_consent) {
        _showMessage(
            'Selecciona nuevamente tu foto y confirma el permiso para reintentar.');
        return;
      }
      await _submit();
      return;
    }
    setState(() => _useOwnVideo = true);
    _showMessage('Selecciona nuevamente el video propio para reintentar.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF070B14),
        foregroundColor: Colors.white,
        title: const Text('Cambiar rostro',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        color: const Color(0xFFD97745),
        backgroundColor: const Color(0xFF0F172A),
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Crea un video diferente',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Usa tu foto en una plantilla o en un clip propio.',
                style: TextStyle(color: Color(0xFF94A3B8), height: 1.4)),
            const SizedBox(height: 14),
            _creditSummary(),
            const SizedBox(height: 24),
            _StepTitle(number: '1', title: 'Elige tu foto'),
            const SizedBox(height: 10),
            FaceSwapMediaPicker(
              photo: _photo,
              onPhotoChanged: (file) => setState(() => _photo = file),
              onVideoChanged: (_) {},
              showVideo: false,
              compact: true,
              disabled: _submitting,
            ),
            const SizedBox(height: 24),
            _StepTitle(number: '2', title: 'Elige el video base'),
            const SizedBox(height: 10),
            _sourceSwitch(),
            const SizedBox(height: 14),
            if (_useOwnVideo)
              FaceSwapMediaPicker(
                video: _video,
                onPhotoChanged: (_) {},
                onVideoChanged: (file) => setState(() => _video = file),
                showPhoto: false,
                showVideo: true,
                disabled: _submitting,
              )
            else
              _templateSelector(),
            if (_useOwnVideo && _video != null ||
                !_useOwnVideo && _templatePreviewUrl != null) ...[
              const SizedBox(height: 16),
              FaceSwapTargetPicker(
                key: ValueKey(
                    '${_useOwnVideo ? _video?.path : _templatePreviewUrl}'),
                localVideo: _useOwnVideo ? _video : null,
                networkVideoUrl: _templatePreviewUrl,
                value: _target,
                onChanged: (target) => setState(() => _target = target),
                disabled: _submitting,
              ),
            ],
            const SizedBox(height: 24),
            _StepTitle(number: '3', title: 'Confirma y genera'),
            const SizedBox(height: 10),
            _consentRow(),
            const SizedBox(height: 14),
            if (_missingMessage != null) ...[
              const SizedBox(height: 10),
              Text(_missingMessage!,
                  style:
                      const TextStyle(color: Color(0xFFFBBF24), fontSize: 12)),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style:
                      const TextStyle(color: Color(0xFFFB7185), fontSize: 12)),
            ],
            if (_activeJob != null) ...[
              const SizedBox(height: 14),
              _jobStatusPanel(_activeJob!),
            ],
            const SizedBox(height: 16),
            SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _canSubmit && !_submitting ? _submit : null,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.auto_awesome),
                  label: Text(_submitting ? 'Enviando…' : 'Generar video'),
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD97745),
                      foregroundColor: Colors.white),
                )),
            if (_resultJob != null) ...[
              const SizedBox(height: 24),
              _resultPanel(),
            ],
            if (_jobs.isNotEmpty) ...[
              const SizedBox(height: 24),
              _historyPanel(),
            ],
          ]),
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    await Future.wait([_loadTemplates(), _loadActiveJob()]);
    final active = _activeJob;
    if (active != null &&
        (active.status == 'queued' || active.status == 'processing')) {
      await _pollJob(active.id);
    }
  }

  Widget _sourceSwitch() => Row(children: [
        Expanded(
            child: _modeButton(
                'Plantillas',
                !_useOwnVideo,
                () => setState(() {
                      _useOwnVideo = false;
                      _video = null;
                      _target = null;
                    }))),
        const SizedBox(width: 8),
        Expanded(
            child: _modeButton(
                'Video propio',
                _useOwnVideo,
                () => setState(() {
                      _useOwnVideo = true;
                      _templateId = null;
                      _target = null;
                    }))),
      ]);

  Widget _modeButton(String label, bool active, VoidCallback onTap) =>
      OutlinedButton(
        onPressed: _submitting ? null : onTap,
        style: OutlinedButton.styleFrom(
            foregroundColor: active ? Colors.white : const Color(0xFF94A3B8),
            backgroundColor:
                active ? const Color(0x33D97745) : Colors.transparent,
            side: BorderSide(
                color: active
                    ? const Color(0xFFD97745)
                    : const Color(0xFF334155))),
        child: Text(label),
      );

  Widget _templateSelector() {
    if (_loadingTemplates) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFD97745)));
    }
    if (_templates.isEmpty) {
      return Text(_error ?? 'No hay plantillas disponibles.',
          style: const TextStyle(color: Color(0xFFFB7185)));
    }
    return FaceSwapTemplateGrid(
      templates: _templates,
      selectedId: _templateId,
      disabled: _submitting,
      onSelect: (value) => setState(() {
        _templateId = value;
        _target = null;
      }),
    );
  }

  Widget _consentRow() => CheckboxListTile(
        value: _consent,
        onChanged: _submitting
            ? null
            : (value) => setState(() => _consent = value == true),
        activeColor: const Color(0xFFD97745),
        contentPadding: EdgeInsets.zero,
        title: const Text('Confirmo que tengo permiso para usar esta foto.',
            style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13)),
      );

  Widget _creditSummary() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x1AD97745),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x66D97745)),
        ),
        child: const Row(
          children: [
            Icon(Icons.toll_outlined, color: Color(0xFFD97745), size: 19),
            SizedBox(width: 9),
            Text(
              'Costo de generación: 3 créditos',
              style: TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );

  Widget _jobStatusPanel(FaceSwapJob job) {
    final status = job.normalizedStatus;
    final isActive = job.status == 'queued' || job.status == 'processing';
    final progress = (job.progressPercent.clamp(0, 100)) / 100;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: status == FaceSwapStatus.failed
                  ? const Color(0x66FB7185)
                  : const Color(0x66D97745))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
              status == FaceSwapStatus.completed
                  ? Icons.check_circle
                  : status == FaceSwapStatus.failed
                      ? Icons.error_outline
                      : Icons.hourglass_top,
              color: status == FaceSwapStatus.failed
                  ? const Color(0xFFFB7185)
                  : const Color(0xFFD97745)),
          const SizedBox(width: 9),
          Expanded(
              child: Text(
                  FaceSwapContract.statusLabel(status ?? FaceSwapStatus.queued),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700))),
          if (isActive)
            const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Color(0xFFD97745))),
        ]),
        if (isActive) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF334155),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFD97745))),
          const SizedBox(height: 5),
          Text('${job.progressPercent}% completado',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        ],
        if (status == FaceSwapStatus.failed && job.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(job.errorMessage!,
              style: const TextStyle(color: Color(0xFFFB7185), fontSize: 12)),
        ],
        if (status == FaceSwapStatus.completed && job.hasResult) ...[
          const SizedBox(height: 8),
          TextButton.icon(
              onPressed: _loadingResult ? null : () => _showResult(job),
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Ver resultado')),
        ],
        if (status == FaceSwapStatus.failed) ...[
          const SizedBox(height: 4),
          TextButton.icon(
              onPressed: () => _retryJob(job),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar')),
        ],
      ]),
    );
  }

  Widget _resultPanel() {
    final controller = _resultController;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFD97745)));
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF263449))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Resultado',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: VideoPlayer(controller))),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            IconButton(
                onPressed: () => setState(() => controller.value.isPlaying
                    ? controller.pause()
                    : controller.play()),
                icon: Icon(controller.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow),
                color: const Color(0xFFD97745)),
            OutlinedButton.icon(
                onPressed: _downloading ? null : () => _downloadResult(),
                icon: const Icon(Icons.download_outlined, size: 17),
                label: Text(_downloading ? 'Guardando…' : 'Descargar'),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact)),
            OutlinedButton.icon(
                onPressed: _downloading ? null : _shareResult,
                icon: const Icon(Icons.share_outlined, size: 17),
                label: const Text('Compartir'),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact)),
          ],
        ),
      ]),
    );
  }

  Widget _historyPanel() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Historial',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ..._jobs.map((job) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(13)),
              child: Row(children: [
                Icon(
                    job.status == 'completed'
                        ? Icons.check_circle_outline
                        : job.status == 'failed'
                            ? Icons.error_outline
                            : Icons.hourglass_empty,
                    color: job.status == 'failed'
                        ? const Color(0xFFFB7185)
                        : const Color(0xFFD97745),
                    size: 20),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(job.template?.title ?? job.sourceVideoFilename,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(
                          FaceSwapContract.statusLabel(
                              job.normalizedStatus ?? FaceSwapStatus.queued),
                          style: const TextStyle(
                              color: Color(0xFF94A3B8), fontSize: 12))
                    ])),
                if (job.status == 'completed' && job.hasResult)
                  IconButton(
                      onPressed: () => _showResult(job),
                      icon: const Icon(Icons.play_arrow),
                      color: const Color(0xFFD97745),
                      tooltip: 'Ver resultado'),
                if (job.status == 'failed')
                  IconButton(
                      onPressed: () => _retryJob(job),
                      icon: const Icon(Icons.refresh),
                      color: const Color(0xFFD97745),
                      tooltip: 'Reintentar'),
              ]),
            )),
      ]);
}

class _StepTitle extends StatelessWidget {
  final String number;
  final String title;
  const _StepTitle({required this.number, required this.title});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 25,
            height: 25,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Color(0x33D97745), shape: BoxShape.circle),
            child: Text(number,
                style: const TextStyle(
                    color: Color(0xFFD97745), fontWeight: FontWeight.w700))),
        const SizedBox(width: 9),
        Text(title,
            style: const TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700))
      ]);
}
