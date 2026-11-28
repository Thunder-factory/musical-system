import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:flutter_application_1/config/humming_config.dart';

class HummingRecorder extends StatefulWidget {
  final ValueChanged<String> onRecordingReady;
  final ValueChanged<String>? onError;
  final bool disabled;

  const HummingRecorder({
    super.key,
    required this.onRecordingReady,
    this.onError,
    this.disabled = false,
  });

  @override
  State<HummingRecorder> createState() => _HummingRecorderState();
}

class _HummingRecorderState extends State<HummingRecorder> {
  final AudioRecorder _recorder = AudioRecorder();
  Timer? _timer;
  DateTime? _startedAt;
  Duration _elapsed = Duration.zero;
  bool _isRecording = false;
  bool _isStopping = false;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (widget.disabled || _isStopping) return;
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!await _recorder.hasPermission()) {
        _reportError('Se necesita permiso para usar el micrófono.');
        return;
      }
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/humming_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          numChannels: 1,
          androidConfig: AndroidRecordConfig(useLegacy: true),
        ),
        path: path,
      );
      if (!await _recorder.isRecording()) {
        throw StateError('El grabador no confirmó el inicio de la captura.');
      }
      _startedAt = DateTime.now();
      _elapsed = Duration.zero;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final startedAt = _startedAt;
        if (startedAt == null || !mounted) return;
        final elapsed = DateTime.now().difference(startedAt);
        setState(() => _elapsed = elapsed);
        if (elapsed.inSeconds >= HummingConfig.maxDurationSeconds) {
          _stopRecording();
        }
      });
      setState(() => _isRecording = true);
    } catch (error, stackTrace) {
      debugPrint('Error al iniciar el micrófono: $error');
      debugPrintStack(stackTrace: stackTrace);
      _reportError(
        'No se pudo iniciar la grabación. Revisa el permiso del micrófono.',
      );
    }
  }

  Future<void> _stopRecording() async {
    if (_isStopping) return;
    _isStopping = true;
    _timer?.cancel();
    _timer = null;
    try {
      final path = await _recorder.stop();
      final elapsed = _elapsed;
      _startedAt = null;
      if (mounted) setState(() => _isRecording = false);
      if (path == null) {
        _reportError('No se pudo guardar la grabación.');
        return;
      }
      if (elapsed.inSeconds < HummingConfig.minDurationSeconds) {
        await _deleteFile(path);
        _reportError(HummingConfig.tooShortMessage);
        return;
      }
      widget.onRecordingReady(path);
    } catch (error, stackTrace) {
      debugPrint('Error al detener el micrófono: $error');
      debugPrintStack(stackTrace: stackTrace);
      _startedAt = null;
      if (mounted) setState(() => _isRecording = false);
      _reportError('No se pudo detener la grabación. Inténtalo nuevamente.');
    } finally {
      _isStopping = false;
    }
  }

  Future<void> _deleteFile(String path) async {
    try {
      await File(path).delete();
    } catch (_) {}
  }

  void _reportError(String message) {
    if (mounted) setState(() => _isRecording = false);
    widget.onError?.call(message);
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _elapsed.inSeconds;
    final duration = '$seconds/${HummingConfig.maxDurationSeconds}s';
    final progress = (_elapsed.inMilliseconds /
            (HummingConfig.maxDurationSeconds * Duration.millisecondsPerSecond))
        .clamp(0.0, 1.0)
        .toDouble();
    final minimumReached =
        _elapsed.inSeconds >= HummingConfig.minDurationSeconds;
    return Column(
      children: [
        Text(
          duration,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          color: minimumReached
              ? const Color(0xFFD97745)
              : const Color(0xFF64748B),
          backgroundColor: const Color(0xFF334155),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${HummingConfig.minDurationLabel}: ${HummingConfig.minDurationSeconds}s',
              style: TextStyle(
                color: minimumReached
                    ? const Color(0xFFD97745)
                    : const Color(0xFF94A3B8),
                fontSize: 11,
                fontWeight: minimumReached ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
            Text(
              '${HummingConfig.maxDurationLabel}: ${HummingConfig.maxDurationSeconds}s',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 10),
        IconButton.filled(
          onPressed: widget.disabled ? null : _toggleRecording,
          iconSize: 34,
          padding: const EdgeInsets.all(18),
          style: IconButton.styleFrom(
            backgroundColor: _isRecording
                ? const Color(0xFFB91C1C)
                : const Color(0xFFD97745),
            foregroundColor: Colors.white,
          ),
          icon: Icon(_isRecording ? Icons.stop : Icons.mic),
        ),
        const SizedBox(height: 4),
        Text(
          _isRecording ? 'Pulsa para detener' : 'Pulsa para grabar',
          style: const TextStyle(color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}
