import 'package:flutter/material.dart';

class SongStyleSelector extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  const SongStyleSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _groups = <String, List<String>>{
    'Género': [
      'Pop',
      'Rock',
      'Lofi',
      'Jazz',
      'Reggaetón',
      'Salsa',
      'Electrónica',
      'Acústico',
    ],
    'Ambiente': [
      'Chill',
      'Melancólico',
      'Feliz',
      'Energético',
      'Romántico',
      'Oscuro',
    ],
    'Ritmo': ['Lento', 'Medio', 'Rápido'],
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Etiquetas de estilo',
            style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ..._groups.entries.map((group) {
          final values = selected.where(group.value.contains).toSet();
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _StyleMultiSelect(
              label: group.key,
              options: group.value,
              selected: values,
              onToggle: (value, enabled) {
                final next = {...selected};
                enabled ? next.add(value) : next.remove(value);
                onChanged(next);
              },
              onRemove: (value) {
                final next = {...selected}..remove(value);
                onChanged(next);
              },
            ),
          );
        }),
      ],
    );
  }
}

class _StyleMultiSelect extends StatelessWidget {
  final String label;
  final List<String> options;
  final Set<String> selected;
  final void Function(String value, bool enabled) onToggle;
  final ValueChanged<String> onRemove;

  const _StyleMultiSelect({
    required this.label,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openOptions(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        isFocused: false,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
          suffixIcon:
              const Icon(Icons.expand_more, color: Color(0xFF94A3B8), size: 20),
          filled: true,
          fillColor: const Color(0xFF0F172A),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD97745))),
        ),
        child: selected.isEmpty
            ? const Text('Seleccionar',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13))
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: selected
                      .map((value) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InputChip(
                              label: Text(value),
                              onDeleted: () => onRemove(value),
                              deleteIconColor: const Color(0xFFD97745),
                              labelStyle: const TextStyle(
                                  color: Color(0xFFE2E8F0), fontSize: 11),
                              backgroundColor: const Color(0x33D97745),
                              side: const BorderSide(color: Color(0x66D97745)),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                          ))
                      .toList(),
                ),
              ),
      ),
    );
  }

  Future<void> _openOptions(BuildContext context) async {
    final current = {...selected};
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF111827),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .72),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: options.map((option) {
                          final checked = current.contains(option);
                          return CheckboxListTile(
                            value: checked,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFFD97745),
                            title: Text(option,
                                style:
                                    const TextStyle(color: Color(0xFFE2E8F0))),
                            onChanged: (value) {
                              setModalState(() {
                                value == true
                                    ? current.add(option)
                                    : current.remove(option);
                              });
                              onToggle(option, value == true);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
