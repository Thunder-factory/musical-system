import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/song_creation_config.dart';

class SongGenerationSummary extends StatelessWidget {
  final SongCreationMode mode;
  final double duration;
  final SongVocalType vocalType;
  final SongLanguage language;
  final List<String> selectedTags;

  const SongGenerationSummary({
    super.key,
    required this.mode,
    required this.duration,
    required this.vocalType,
    required this.language,
    required this.selectedTags,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.receipt_long_outlined,
                color: Color(0xFFD97745), size: 19),
            const SizedBox(width: 8),
            const Text('Resumen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${SongCreationConfig.creditCost} crédito',
                style: const TextStyle(
                    color: Color(0xFFD97745), fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 14),
          _row('Modo', _modeLabel(mode)),
          _row('Duración', '${duration.toInt()} segundos'),
          _row('Voz', _vocalLabel(vocalType)),
          _row('Idioma', _languageLabel(language)),
          _styleSummary(),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 12))),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _styleSummary() => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
                child: Text('Estilos',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12))),
            Expanded(
              flex: 2,
              child: Text(
                selectedTags.isEmpty
                    ? 'Sin preferencias'
                    : selectedTags.join(' · '),
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );

  String _modeLabel(SongCreationMode value) => switch (value) {
        SongCreationMode.description => 'Descripción',
        SongCreationMode.exactLyrics => 'Letra exacta',
        SongCreationMode.autoLyrics => 'Letra IA',
      };

  String _vocalLabel(SongVocalType value) => switch (value) {
        SongVocalType.auto => 'Automática',
        SongVocalType.female => 'Voz femenina',
        SongVocalType.male => 'Voz masculina',
      };

  String _languageLabel(SongLanguage value) =>
      value == SongLanguage.es ? 'Español' : 'Inglés';
}
