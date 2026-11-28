enum FaceSwapStatus { queued, processing, completed, failed }

class FaceSwapContract {
  const FaceSwapContract._();

  static const int creditCost = 3;
  static const int maxVideoSeconds = 15;
  static const int maxPhotoMegabytes = 8;
  static const int maxVideoMegabytes = 50;
  static const int minPhotoSidePixels = 128;
  static const double videoDurationToleranceSeconds = 0.5;

  static const List<String> photoExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> videoExtensions = ['mp4', 'mov', 'webm'];

  static const String photoAccept = '.jpg,.jpeg,.png,.webp';
  static const String videoAccept = '.mp4,.mov,.webm';

  static FaceSwapStatus? statusFromApi(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'queued' => FaceSwapStatus.queued,
      'processing' => FaceSwapStatus.processing,
      'completed' => FaceSwapStatus.completed,
      'failed' => FaceSwapStatus.failed,
      _ => null,
    };
  }

  static String statusLabel(FaceSwapStatus status) => switch (status) {
        FaceSwapStatus.queued => 'En cola',
        FaceSwapStatus.processing => 'Procesando',
        FaceSwapStatus.completed => 'Video listo',
        FaceSwapStatus.failed => 'Error',
      };

  static String errorMessage({int? statusCode, String? backendMessage}) {
    final detail = backendMessage?.trim();
    return switch (statusCode) {
      400 => detail?.isNotEmpty == true
          ? detail!
          : 'Revisa los archivos y los datos enviados.',
      402 => 'No tienes créditos suficientes para cambiar el rostro.',
      404 => 'La plantilla o el trabajo de FaceSwap no está disponible.',
      409 => 'Ya tienes un video en proceso. Espera a que termine.',
      500 => 'No se pudo iniciar el procesamiento. Inténtalo nuevamente.',
      _ => detail?.isNotEmpty == true
          ? detail!
          : 'No se pudo completar el cambio de rostro.',
    };
  }
}
