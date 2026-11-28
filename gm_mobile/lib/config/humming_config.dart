enum HummingStatus {
  queued,
  processing,
  completed,
  failed,
}

extension HummingStatusValue on HummingStatus {
  String get apiValue => switch (this) {
        HummingStatus.queued => 'queued',
        HummingStatus.processing => 'processing',
        HummingStatus.completed => 'completed',
        HummingStatus.failed => 'failed',
      };

  String get label => switch (this) {
        HummingStatus.queued => 'En cola',
        HummingStatus.processing => 'Procesando',
        HummingStatus.completed => 'Listo',
        HummingStatus.failed => 'Error',
      };

  static HummingStatus fromApi(Object? value) {
    return switch ('$value'.trim().toLowerCase()) {
      'queued' => HummingStatus.queued,
      'processing' => HummingStatus.processing,
      'completed' => HummingStatus.completed,
      'failed' => HummingStatus.failed,
      _ => HummingStatus.failed,
    };
  }
}

class HummingConfig {
  HummingConfig._();

  static const int minDurationSeconds = 8;
  static const int maxDurationSeconds = 30;
  static const int creditCost = 1;
  static const String minDurationLabel = 'Mínimo recomendado';
  static const String maxDurationLabel = 'Máximo permitido';

  static const String missingAudioMessage =
      'Selecciona o graba un audio para continuar.';
  static const String invalidAudioMessage =
      'El audio seleccionado no es válido.';
  static const String tooShortMessage =
      'El tarareo debe durar al menos 8 segundos.';
  static const String tooLongMessage =
      'El tarareo no puede durar más de 30 segundos.';

  static String statusMessage(HummingStatus status) => switch (status) {
        HummingStatus.queued => 'Tu tarareo está en cola.',
        HummingStatus.processing =>
          'Estamos convirtiendo tu tarareo en una canción.',
        HummingStatus.completed => 'Tu canción está lista.',
        HummingStatus.failed => 'No se pudo procesar tu tarareo.',
      };

  static String stageMessage(String stage) =>
      switch (stage.trim().toLowerCase()) {
        'ingesta' => 'Preparando tu grabación.',
        'preprocesado' => 'Limpiando el audio.',
        'melodia' => 'Detectando tu melodía.',
        'limpieza' => 'Afinando las notas.',
        'analisis' => 'Analizando ritmo y tonalidad.',
        'armonia' => 'Armando los acordes.',
        'estilo' => 'Eligiendo el estilo.',
        'arreglo' => 'Creando el arreglo musical.',
        'render' => 'Generando la canción.',
        'subida' => 'Guardando el resultado.',
        'completado' => 'Listo.',
        _ => stage.trim().isEmpty ? 'Procesando tu tarareo.' : stage,
      };

  static String errorMessage({int? statusCode}) => switch (statusCode) {
        400 => 'Revisa el audio seleccionado e inténtalo nuevamente.',
        401 => 'Tu sesión expiró. Inicia sesión nuevamente.',
        402 => 'No tienes créditos suficientes para procesar el tarareo.',
        500 => 'No se pudo procesar el tarareo. Inténtalo más tarde.',
        _ => 'No se pudo conectar con el servicio de tarareo.',
      };
}
