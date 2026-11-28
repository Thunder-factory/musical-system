import 'package:flutter/material.dart';

class HummingSourceSelector extends StatelessWidget {
  final bool recordMode;
  final ValueChanged<bool> onChanged;
  final bool disabled;

  const HummingSourceSelector({
    super.key,
    required this.recordMode,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment<bool>(
          value: true,
          icon: Icon(Icons.mic),
          label: Text('Grabar'),
        ),
        ButtonSegment<bool>(
          value: false,
          icon: Icon(Icons.audio_file_outlined),
          label: Text('Subir audio'),
        ),
      ],
      selected: {recordMode},
      onSelectionChanged: disabled ? null : (values) => onChanged(values.first),
      style: SegmentedButton.styleFrom(
        foregroundColor: const Color(0xFFE2E8F0),
        selectedForegroundColor: Colors.white,
        selectedBackgroundColor: const Color(0xFFD97745),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
