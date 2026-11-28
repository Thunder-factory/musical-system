import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class HummingAudioPicker extends StatelessWidget {
  final ValueChanged<PlatformFile> onAudioSelected;
  final ValueChanged<String>? onError;
  final bool disabled;

  const HummingAudioPicker({
    super.key,
    required this.onAudioSelected,
    this.onError,
    this.disabled = false,
  });

  static const _allowedExtensions = [
    'aac',
    'flac',
    'm4a',
    'mp3',
    'ogg',
    'wav',
    'webm',
  ];

  Future<void> _pickAudio() async {
    if (disabled) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
        withData: false,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      if (file.path == null || file.path!.trim().isEmpty) {
        onError?.call('No se pudo acceder al archivo seleccionado.');
        return;
      }
      onAudioSelected(file);
    } catch (_) {
      onError?.call('No se pudo seleccionar el audio.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: disabled ? null : _pickAudio,
      icon: const Icon(Icons.audio_file_outlined),
      label: const Text('Seleccionar audio'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFF475569)),
        minimumSize: const Size.fromHeight(44),
      ),
    );
  }
}
