import 'package:flutter/material.dart';

import 'package:flutter_application_1/config/song_creation_config.dart';

class SongGenerationSettings extends StatelessWidget {
  final double duration;
  final SongVocalType vocalType;
  final SongLanguage language;
  final double guidanceScale;
  final int inferStep;
  final ValueChanged<double> onDurationChanged;
  final ValueChanged<SongVocalType> onVocalTypeChanged;
  final ValueChanged<SongLanguage> onLanguageChanged;
  final ValueChanged<double> onGuidanceScaleChanged;
  final ValueChanged<int> onInferStepChanged;
  final bool enabled;

  const SongGenerationSettings({
    super.key,
    required this.duration,
    required this.vocalType,
    required this.language,
    required this.guidanceScale,
    required this.inferStep,
    required this.onDurationChanged,
    required this.onVocalTypeChanged,
    required this.onLanguageChanged,
    required this.onGuidanceScaleChanged,
    required this.onInferStepChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_summary,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
        IconButton(
          tooltip: 'Ajustes de generación',
          icon: Icon(Icons.tune,
              color:
                  enabled ? const Color(0xFFD97745) : const Color(0xFF64748B)),
          onPressed: enabled
              ? () => showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: const Color(0xFF111827),
                    showDragHandle: true,
                    builder: (_) => SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ajustes de generación',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 20),
                            _dropdown<double>(
                              'Duración',
                              duration,
                              [
                                for (final value
                                    in SongCreationConfig.durationOptions)
                                  DropdownMenuItem(
                                      value: value,
                                      child: Text(_durationLabel(value))),
                              ],
                              onDurationChanged,
                            ),
                            _dropdown<SongVocalType>(
                              'Tipo de voz',
                              vocalType,
                              const [
                                DropdownMenuItem(
                                    value: SongVocalType.auto,
                                    child: Text('Automática')),
                                DropdownMenuItem(
                                    value: SongVocalType.female,
                                    child: Text('Voz femenina')),
                                DropdownMenuItem(
                                    value: SongVocalType.male,
                                    child: Text('Voz masculina')),
                              ],
                              onVocalTypeChanged,
                            ),
                            _dropdown<SongLanguage>(
                              'Idioma',
                              language,
                              const [
                                DropdownMenuItem(
                                    value: SongLanguage.es,
                                    child: Text('Español')),
                                DropdownMenuItem(
                                    value: SongLanguage.en,
                                    child: Text('Inglés')),
                              ],
                              onLanguageChanged,
                            ),
                            _slider('Fidelidad al prompt', guidanceScale, 1, 30,
                                0.5, onGuidanceScaleChanged),
                            _slider(
                                'Pasos de refinado',
                                inferStep.toDouble(),
                                20,
                                200,
                                5,
                                (value) => onInferStepChanged(value.round())),
                          ],
                        ),
                      ),
                    ),
                  )
              : null,
        ),
      ],
    );
  }

  String get _summary {
    final vocal = switch (vocalType) {
      SongVocalType.auto => 'Auto',
      SongVocalType.female => 'Femenina',
      SongVocalType.male => 'Masculina',
    };
    final languageLabel = language == SongLanguage.es ? 'ES' : 'EN';
    return '${duration.toInt()} s · $vocal · $languageLabel';
  }

  Widget _dropdown<T>(
    String label,
    T value,
    List<DropdownMenuItem<T>> items,
    ValueChanged<T> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        items: items,
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
        dropdownColor: const Color(0xFF172033),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
          filled: true,
          fillColor: const Color(0xFF0F172A),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    double step,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
              child: Text(label, style: const TextStyle(color: Colors.white))),
          Text(
            value == value.roundToDouble()
                ? value.toInt().toString()
                : value.toStringAsFixed(1),
            style: const TextStyle(color: Color(0xFF94A3B8)),
          ),
        ]),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          activeColor: const Color(0xFFD97745),
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  String _durationLabel(double value) => switch (value) {
        40 => '30–40 segundos',
        60 => '1 minuto',
        150 => '2:30+ minutos',
        _ => '${value.toInt()} segundos',
      };
}
