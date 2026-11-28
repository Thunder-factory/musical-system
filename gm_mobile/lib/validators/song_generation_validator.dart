import 'package:flutter_application_1/config/song_creation_config.dart';

String? validateSongGeneration({
  required String title,
  required SongCreationMode mode,
  required String description,
  required String prompt,
  required String lyrics,
  required String describedLyrics,
  required Iterable<String> selectedTags,
  required double duration,
}) {
  if (title.trim().isEmpty) {
    return 'Escribe un título para la canción.';
  }

  if (mode.requiresDescription && description.trim().isEmpty) {
    return 'Describe qué quieres escuchar en tu canción.';
  }

  if (mode.requiresPromptOrTags &&
      prompt.trim().isEmpty &&
      !selectedTags.any((tag) => tag.trim().isNotEmpty)) {
    return 'Especifica el estilo musical o selecciona una etiqueta.';
  }

  if (mode.requiresExactLyrics && lyrics.trim().isEmpty) {
    return 'Escribe la letra exacta de la canción.';
  }

  if (mode.requiresDescribedLyrics && describedLyrics.trim().isEmpty) {
    return 'Describe de qué trata la letra.';
  }

  if (!SongCreationConfig.durationOptions.contains(duration)) {
    return 'Selecciona una duración válida para la canción.';
  }

  return null;
}
