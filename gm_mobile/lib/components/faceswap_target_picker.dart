import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_application_1/models/faceswap_job.dart';

class FaceSwapTargetPicker extends StatefulWidget {
  final XFile? localVideo;
  final String? networkVideoUrl;
  final FaceTarget? value;
  final ValueChanged<FaceTarget?> onChanged;
  final bool disabled;

  const FaceSwapTargetPicker({
    super.key,
    this.localVideo,
    this.networkVideoUrl,
    this.value,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  State<FaceSwapTargetPicker> createState() => _FaceSwapTargetPickerState();
}

class _FaceSwapTargetPickerState extends State<FaceSwapTargetPicker> {
  VideoPlayerController? _controller;
  double _position = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant FaceSwapTargetPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localVideo?.path != widget.localVideo?.path ||
        oldWidget.networkVideoUrl != widget.networkVideoUrl) {
      _initialize();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final previous = _controller;
    _controller = null;
    await previous?.dispose();
    final controller = widget.localVideo != null
        ? VideoPlayerController.file(File(widget.localVideo!.path))
        : widget.networkVideoUrl != null
            ? VideoPlayerController.networkUrl(
                Uri.parse(widget.networkVideoUrl!))
            : null;
    if (controller == null) return;
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      controller.addListener(_onVideoChanged);
      setState(() => _controller = controller);
    } catch (_) {
      await controller.dispose();
    }
  }

  void _onVideoChanged() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final seconds = controller.value.position.inMilliseconds / 1000;
    if ((seconds - _position).abs() > 0.05) {
      setState(() => _position = seconds);
    }
  }

  void _seek(double seconds) {
    final controller = _controller;
    if (controller == null) return;
    controller.seekTo(Duration(milliseconds: (seconds * 1000).round()));
    setState(() => _position = seconds);
    if (widget.value != null) {
      widget.onChanged(widget.value!.copyWith(referenceTimeSeconds: seconds));
    }
  }

  void _selectFace(TapDownDetails details, double width, double height) {
    if (widget.disabled || _controller == null) return;
    final x = (details.localPosition.dx / width).clamp(0.0, 1.0);
    final y = (details.localPosition.dy / height).clamp(0.0, 1.0);
    widget.onChanged(FaceTarget(
      referenceTimeSeconds: _position,
      faceX: x,
      faceY: y,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child:
            Center(child: CircularProgressIndicator(color: Color(0xFFD97745))),
      );
    }
    final duration = controller.value.duration.inMilliseconds / 1000;
    final marker = widget.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Selecciona el rostro (opcional)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      const Text('Pausa el video, ubica la cara en el fotograma y tócala.',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (_, constraints) {
        final width = constraints.maxWidth;
        final height = width / controller.value.aspectRatio;
        return GestureDetector(
          onTapDown: (details) => _selectFace(details, width, height),
          child: Stack(children: [
            SizedBox(
                width: width, height: height, child: VideoPlayer(controller)),
            if (marker != null)
              Positioned(
                left: (marker.faceX * width).clamp(10.0, width - 10),
                top: (marker.faceY * height).clamp(10.0, height - 10),
                child: IgnorePointer(
                    child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color(0xFFD97745), width: 3),
                            color: const Color(0x33D97745)))),
              ),
          ]),
        );
      }),
      Row(children: [
        IconButton(
          onPressed: widget.disabled
              ? null
              : () => setState(() => controller.value.isPlaying
                  ? controller.pause()
                  : controller.play()),
          icon:
              Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
          color: const Color(0xFFD97745),
        ),
        Expanded(
            child: Slider(
          value: _position.clamp(0.0, duration > 0 ? duration : 0.01),
          max: duration > 0 ? duration : 0.01,
          onChanged: widget.disabled ? null : _seek,
          activeColor: const Color(0xFFD97745),
        )),
        Text('${_format(_position)} / ${_format(duration)}',
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
      ]),
      if (marker != null)
        Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
                onPressed:
                    widget.disabled ? null : () => widget.onChanged(null),
                icon: const Icon(Icons.clear, size: 16),
                label: const Text('Quitar selección'))),
    ]);
  }

  String _format(double seconds) {
    final total = seconds.round();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
  }
}
