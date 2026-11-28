import 'dart:async';

import 'package:flutter_application_1/models/song_generation.dart';
import 'package:flutter_application_1/services/song_service.dart';

typedef SongGenerationStatusCallback = void Function(SongGenerationJob job);
typedef SongGenerationErrorCallback = void Function(Object error);

class SongGenerationPoller {
  SongGenerationPoller({this.interval = const Duration(seconds: 5)});

  final Duration interval;
  Timer? _timer;
  String? _jobId;
  bool _requestInFlight = false;
  int _generation = 0;

  bool get isPolling => _timer != null || _requestInFlight;

  void start({
    required String jobId,
    required SongGenerationStatusCallback onStatus,
    required SongGenerationErrorCallback onError,
  }) {
    cancel();
    final generation = ++_generation;
    _jobId = jobId;

    Future<void> poll() async {
      if (_requestInFlight || generation != _generation || _jobId != jobId) {
        return;
      }

      _requestInFlight = true;
      try {
        final job = await SongService.getGenerationJob(jobId);
        if (generation != _generation || _jobId != jobId) return;

        onStatus(job);
        if (_isTerminal(job.normalizedStatus)) {
          cancel();
        }
      } catch (error) {
        if (generation != _generation || _jobId != jobId) return;
        onError(error);
      } finally {
        if (generation == _generation && _jobId == jobId) {
          _requestInFlight = false;
        }
      }
    }

    unawaited(poll());
    _timer = Timer.periodic(interval, (_) => unawaited(poll()));
  }

  void cancel() {
    _generation++;
    _timer?.cancel();
    _timer = null;
    _jobId = null;
    _requestInFlight = false;
  }

  void dispose() => cancel();

  bool _isTerminal(SongGenerationStatus status) => switch (status) {
        SongGenerationStatus.ready ||
        SongGenerationStatus.error ||
        SongGenerationStatus.noCredits =>
          true,
        SongGenerationStatus.queued || SongGenerationStatus.processing => false,
      };
}
