import 'package:flutter/material.dart';

import 'package:flutter_application_1/models/faceswap_job.dart';

class FaceSwapTemplateGrid extends StatelessWidget {
  final List<FaceSwapTemplate> templates;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final bool disabled;

  const FaceSwapTemplateGrid({
    super.key,
    required this.templates,
    required this.selectedId,
    required this.onSelect,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 205,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: templates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final template = templates[index];
          final selected = template.id == selectedId;
          return SizedBox(
            width: 150,
            child: _TemplateCard(
              template: template,
              selected: selected,
              disabled: disabled,
              onTap: () => onSelect(template.id),
            ),
          );
        },
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final FaceSwapTemplate template;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  const _TemplateCard({
    required this.template,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? const Color(0xFFD97745) : const Color(0xFF263449);

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${template.title}, ${template.durationSeconds.toStringAsFixed(1)} segundos',
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: template.thumbnailUrl == null
                        ? Container(
                            width: double.infinity,
                            color: const Color(0xFF1E293B),
                            child: const Icon(
                              Icons.video_library_outlined,
                              color: Color(0xFFD97745),
                              size: 28,
                            ),
                          )
                        : Image.network(
                            template.thumbnailUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFF1E293B),
                              child: const Center(
                                child: Icon(
                                  Icons.video_library_outlined,
                                  color: Color(0xFFD97745),
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  template.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${template.durationSeconds.toStringAsFixed(1)} s',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFFD97745),
                        size: 16,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
