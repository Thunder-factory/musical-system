enum KaraokeStatus { none, queued, processing, ready, failed }

class KaraokeStatusInfo {
  const KaraokeStatusInfo._();

  static KaraokeStatus fromApi(String? value) {
    if (value == null || value.trim().isEmpty) return KaraokeStatus.none;
    switch (value) {
      case 'queued':
        return KaraokeStatus.queued;
      case 'processing':
        return KaraokeStatus.processing;
      case 'ready':
        return KaraokeStatus.ready;
      case 'failed':
        return KaraokeStatus.failed;
      default:
        // Un estado nuevo del backend no debe parecer una canción sin Karaoke
        // ni permitir iniciar un proceso duplicado desde el cliente.
        return KaraokeStatus.processing;
    }
  }

  static String catalogLabel(KaraokeStatus status) => switch (status) {
        KaraokeStatus.none => 'Disponible',
        KaraokeStatus.queued || KaraokeStatus.processing => 'Procesando',
        KaraokeStatus.ready => 'Disponible',
        KaraokeStatus.failed => 'Reintentar',
      };

  static String libraryLabel(KaraokeStatus status) => switch (status) {
        KaraokeStatus.none => 'Sin Karaoke',
        KaraokeStatus.queued => 'En cola',
        KaraokeStatus.processing => 'Procesando',
        KaraokeStatus.ready => 'Listo para cantar',
        KaraokeStatus.failed => 'Procesamiento fallido',
      };

  static String actionLabel(KaraokeStatus status) => switch (status) {
        KaraokeStatus.none => 'Generar',
        KaraokeStatus.queued || KaraokeStatus.processing => 'Ver progreso',
        KaraokeStatus.ready => 'Cantar',
        KaraokeStatus.failed => 'Reintentar',
      };
}
