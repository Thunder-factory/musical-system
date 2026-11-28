import 'dart:async';

import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/services/humming_service.dart';

typedef HummingStatusCallback = void Function(HummingJob job);
typedef HummingErrorCallback = void Function(Object error);

class HummingPoller {
  HummingPoller({this.interval = const Duration(seconds: 5)});

  final Duration interval;
  Timer? _timer;
  String? _jobId;
  bool _requestInFlight = false;
  int _generation = 0;

  bool get isPolling => _timer != null || _requestInFlight;

  void start({
    required String jobId,
    required HummingStatusCallback onStatus,
    required HummingErrorCallback onError,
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
        final job = await HummingService.getJob(jobId);
        if (generation != _generation || _jobId != jobId) return;

        onStatus(job);
        if (!job.isActive) cancel();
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
}
