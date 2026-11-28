import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_application_1/models/faceswap.dart';

class FaceSwapMediaPicker extends StatefulWidget {
  final XFile? photo;
  final XFile? video;
  final ValueChanged<XFile?> onPhotoChanged;
  final ValueChanged<XFile?> onVideoChanged;
  final bool disabled;
  final bool showVideo;
  final bool showPhoto;
  final bool compact;

  const FaceSwapMediaPicker({
    super.key,
    this.photo,
    this.video,
    required this.onPhotoChanged,
    required this.onVideoChanged,
    this.disabled = false,
    this.showVideo = true,
    this.showPhoto = true,
    this.compact = false,
  });

  @override
  State<FaceSwapMediaPicker> createState() => _FaceSwapMediaPickerState();
}

class _FaceSwapMediaPickerState extends State<FaceSwapMediaPicker> {
  final ImagePicker _picker = ImagePicker();
  VideoPlayerController? _videoController;
  String? _photoError;
  String? _videoError;
  bool _readingVideo = false;

  @override
  void initState() {
    super.initState();
    _prepareVideoPreview(widget.video);
  }

  @override
  void didUpdateWidget(covariant FaceSwapMediaPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video?.path != widget.video?.path) {
      _prepareVideoPreview(widget.video);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final source = await _chooseSource('foto');
    if (source == null || widget.disabled) return;
    final file = await _picker.pickImage(source: source, imageQuality: 90);
    if (file == null || !mounted) return;
    final error = await _validateFile(
      file,
      allowedExtensions: FaceSwapContract.photoExtensions,
      maxMegabytes: FaceSwapContract.maxPhotoMegabytes,
      label: 'foto',
    );
    if (!mounted) return;
    setState(() => _photoError = error);
    widget.onPhotoChanged(error == null ? file : null);
  }

  Future<void> _chooseVideo() async {
    final source = await _chooseSource('video');
    if (source == null || widget.disabled) return;
    final file = await _picker.pickVideo(source: source);
    if (file == null || !mounted) return;
    final error = await _validateFile(
      file,
      allowedExtensions: FaceSwapContract.videoExtensions,
      maxMegabytes: FaceSwapContract.maxVideoMegabytes,
      label: 'video',
    );
    if (error != null || !mounted) {
      if (mounted) setState(() => _videoError = error);
      if (mounted) widget.onVideoChanged(null);
      return;
    }
    setState(() {
      _videoError = null;
      _readingVideo = true;
    });
    final durationError = await _validateVideoDuration(file);
    if (!mounted) return;
    setState(() {
      _videoError = durationError;
      _readingVideo = false;
    });
    widget.onVideoChanged(durationError == null ? file : null);
  }

  Future<ImageSource?> _chooseSource(String type) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF172033),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(0xFFD97745)),
              title: Text('Elegir $type de la galería',
                  style: const TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(0xFFD97745)),
              title: Text('Tomar $type con la cámara',
                  style: const TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<String?> _validateFile(
    XFile file, {
    required List<String> allowedExtensions,
    required int maxMegabytes,
    required String label,
  }) async {
    final extension =
        file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '';
    if (!allowedExtensions.contains(extension)) {
      return label == 'foto'
          ? 'Solo se aceptan fotos JPG, PNG o WEBP.'
          : 'Solo se aceptan videos MP4, MOV o WEBM.';
    }
    final size = await file.length();
    if (size == 0) return 'El $label está vacío.';
    if (size > maxMegabytes * 1024 * 1024) {
      return 'El $label excede el límite de $maxMegabytes MB.';
    }
    return null;
  }

  Future<String?> _validateVideoDuration(XFile file) async {
    final controller = VideoPlayerController.file(File(file.path));
    try {
      await controller.initialize();
      final seconds = controller.value.duration.inMilliseconds / 1000;
      if (seconds >
          FaceSwapContract.maxVideoSeconds +
              FaceSwapContract.videoDurationToleranceSeconds) {
        return 'El video debe durar como máximo ${FaceSwapContract.maxVideoSeconds} segundos.';
      }
      return null;
    } catch (_) {
      return 'El archivo no contiene un video reproducible.';
    } finally {
      await controller.dispose();
    }
  }

  Future<void> _prepareVideoPreview(XFile? file) async {
    final previous = _videoController;
    _videoController = null;
    await previous?.dispose();
    if (file == null || !mounted) return;
    final controller = VideoPlayerController.file(File(file.path));
    try {
      await controller.initialize();
      if (!mounted || widget.video?.path != file.path) {
        await controller.dispose();
        return;
      }
      controller.setLooping(true);
      setState(() => _videoController = controller);
    } catch (_) {
      await controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showPhoto)
          _mediaSection(
            title: 'Tu foto',
            subtitle: 'Una foto clara, de frente y con una sola cara.',
            compact: widget.compact,
            icon: Icons.face_retouching_natural,
            file: widget.photo,
            error: _photoError,
            preview: widget.photo == null
                ? null
                : ClipOval(
                    child: Image.file(File(widget.photo!.path),
                        width: 76, height: 76, fit: BoxFit.cover)),
            onChoose: _choosePhoto,
            onRemove: () {
              setState(() => _photoError = null);
              widget.onPhotoChanged(null);
            },
          ),
        if (widget.showVideo) ...[
          const SizedBox(height: 18),
          _mediaSection(
            title: 'Video base',
            subtitle:
                'Usa una plantilla o un video propio de hasta 15 segundos.',
            compact: widget.compact,
            icon: Icons.video_library_outlined,
            file: widget.video,
            error: _videoError,
            preview: widget.video == null
                ? null
                : _videoController?.value.isInitialized == true
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!)))
                    : const SizedBox(
                        width: 76,
                        height: 76,
                        child: Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFFD97745)))),
            onChoose: _chooseVideo,
            onRemove: () {
              setState(() => _videoError = null);
              widget.onVideoChanged(null);
            },
          ),
        ],
      ],
    );
  }

  Widget _mediaSection({
    required String title,
    required String subtitle,
    required bool compact,
    required IconData icon,
    required XFile? file,
    required String? error,
    required Widget? preview,
    required VoidCallback onChoose,
    required VoidCallback onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact)
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
        if (!compact) ...[
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        ],
        const SizedBox(height: 10),
        if (file == null)
          OutlinedButton.icon(
            onPressed: widget.disabled || _readingVideo ? null : onChoose,
            icon: Icon(icon, size: 19),
            label: Text(_readingVideo && title == 'Video base'
                ? 'Validando video…'
                : 'Seleccionar'),
            style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD97745),
                side: const BorderSide(color: Color(0x66D97745)),
                minimumSize: const Size.fromHeight(46)),
          )
        else
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF263449))),
            child: Row(children: [
              SizedBox(width: 76, height: 76, child: preview),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(file.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12))),
              IconButton(
                  onPressed: widget.disabled ? null : onChoose,
                  icon: const Icon(Icons.edit_outlined),
                  color: const Color(0xFFD97745),
                  tooltip: 'Cambiar'),
              IconButton(
                  onPressed: widget.disabled ? null : onRemove,
                  icon: const Icon(Icons.delete_outline),
                  color: const Color(0xFFFB7185),
                  tooltip: 'Eliminar'),
            ]),
          ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(error,
              style: const TextStyle(color: Color(0xFFFB7185), fontSize: 12)),
        ],
      ],
    );
  }
}
