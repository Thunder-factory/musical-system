import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/song_creation_config.dart';

class SongCreationModeSelector extends StatelessWidget {
  final SongCreationMode value;
  final ValueChanged<SongCreationMode> onChanged;

  const SongCreationModeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Modo de creación',
            style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SegmentedButton<SongCreationMode>(
          segments: const [
            ButtonSegment(
              value: SongCreationMode.description,
              label: Text('Descripción'),
              icon: Icon(Icons.auto_awesome, size: 16),
            ),
            ButtonSegment(
              value: SongCreationMode.exactLyrics,
              label: Text('Letra exacta'),
              icon: Icon(Icons.notes, size: 16),
            ),
            ButtonSegment(
              value: SongCreationMode.autoLyrics,
              label: Text('Letra IA'),
              icon: Icon(Icons.edit_note, size: 16),
            ),
          ],
          selected: {value},
          onSelectionChanged: (selection) => onChanged(selection.first),
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            textStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
