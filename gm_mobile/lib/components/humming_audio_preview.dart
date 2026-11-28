import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/humming_config.dart';

class HummingAudioPreview extends StatefulWidget {
  final String filePath;
  final String? fileName;
  final VoidCallback? onRemove;
  final ValueChanged<Duration?>? onDurationChanged;
  final ValueChanged<String>? onValidationError;

  const HummingAudioPreview({
    super.key,
    required this.filePath,
    this.fileName,
    this.onRemove,
    this.onDurationChanged,
    this.onValidationError,
  });

  @override
  State<HummingAudioPreview> createState() => _HummingAudioPreviewState();
}

class _HummingAudioPreviewState extends State<HummingAudioPreview> {
  final AudioPlayer _player = AudioPlayer();
  Duration? _duration;
  Duration _position = Duration.zero;
  bool _loading = true;
  bool _isPlaying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _loadAudio();
  }

  @override
  void didUpdateWidget(covariant HummingAudioPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _player.stop();
      _position = Duration.zero;
      _loadAudio();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadAudio() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _player.setSourceDeviceFile(widget.filePath);
      final duration = await _player.getDuration();
      if (!mounted) return;
      final validationError = _validateDuration(duration);
      setState(() {
        _duration = duration;
        _loading = false;
        _error = validationError;
      });
      widget.onDurationChanged?.call(duration);
      if (validationError != null) {
        widget.onValidationError?.call(validationError);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = HummingConfig.invalidAudioMessage;
      });
      widget.onDurationChanged?.call(null);
      widget.onValidationError?.call(HummingConfig.invalidAudioMessage);
    }
  }

  String? _validateDuration(Duration? duration) {
    if (duration == null || duration == Duration.zero) {
      return HummingConfig.invalidAudioMessage;
    }
    if (duration.inMilliseconds < HummingConfig.minDurationSeconds * 1000) {
      return HummingConfig.tooShortMessage;
    }
    if (duration.inMilliseconds > HummingConfig.maxDurationSeconds * 1000) {
      return HummingConfig.tooLongMessage;
    }
    return null;
  }

  Future<void> _togglePlayback() async {
    if (_duration == null || _error != null) return;
    if (_isPlaying) {
      await _player.pause();
    } else {
      if (_position >= _duration!) await _player.seek(Duration.zero);
      await _player.resume();
    }
  }

  String _format(Duration duration) =>
      '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final duration = _duration ?? Duration.zero;
    final maxMilliseconds = duration.inMilliseconds.toDouble();
    final currentMilliseconds =
        _position.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _loading || _error != null ? null : _togglePlayback,
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                color: const Color(0xFFD97745),
                tooltip: _isPlaying ? 'Pausar audio' : 'Reproducir audio',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                padding: EdgeInsets.zero,
              ),
              Expanded(
                child: Text(
                  widget.fileName ?? 'Audio seleccionado',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              if (widget.onRemove != null)
                IconButton(
                  onPressed: _isPlaying ? null : widget.onRemove,
                  icon: const Icon(Icons.delete_outline),
                  color: const Color(0xFFF87171),
                  tooltip: 'Eliminar audio',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          if (_loading)
            const LinearProgressIndicator(
              color: Color(0xFFD97745),
              backgroundColor: Color(0xFF334155),
            )
          else ...[
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFFD97745),
                inactiveTrackColor: const Color(0xFF334155),
              ),
              child: Slider(
                value: maxMilliseconds == 0 ? 0 : currentMilliseconds,
                max: maxMilliseconds == 0 ? 1 : maxMilliseconds,
                onChanged: _error != null
                    ? null
                    : (value) => _player.seek(
                          Duration(milliseconds: value.round()),
                        ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_format(_position),
                    style: const TextStyle(color: Color(0xFF94A3B8))),
                Text(_format(duration),
                    style: const TextStyle(color: Color(0xFF94A3B8))),
              ],
            ),
          ],
          if (_error != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFF87171))),
              ),
            ),
        ],
      ),
    );
  }
}
