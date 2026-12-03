/// Alarm emitted by [HeartMonitor] after R-peak and RR analysis.
enum HeartAlarmType { asystole, bradycardia, tachycardia }

/// Monitor for R-peak detection and simple rhythm alarm classification.
///
/// The detector expects a normalized ECG-like signal. In the application raw
/// ADC samples are normalized before they are passed here.
class HeartMonitor {
  HeartMonitor(this.sampleRate);

  /// ECG sampling rate in Hz.
  final double sampleRate;

  /// Amplitude threshold for normalized R-peak detection.
  double threshold = 0.8;

  /// Time after a detected peak when another peak cannot be detected.
  final double refractoryPeriod = 0.2;

  double _currentTime = 0.0;
  double _lastPeakTime = 0.0;
  double? _firstSampleTime;
  final List<double> _peakTimes = [];
  final List<double> _rrIntervals = [];

  bool _asystoleAlarm = false;
  bool _bradycardiaAlarm = false;
  bool _tachycardiaAlarm = false;

  /// Processes one normalized ECG sample.
  void processSample(double sample, {double? time}) {
    if (time != null) {
      _currentTime = time;
    } else {
      _currentTime += 1.0 / sampleRate;
    }
    _firstSampleTime ??= _currentTime;

    if (_detectPeak(sample)) {
      _handlePeak(_currentTime);
    }

    _updateAlarms();
  }

  bool _detectPeak(double sample) {
    if (sample > threshold &&
        (_currentTime - _lastPeakTime) > refractoryPeriod) {
      _lastPeakTime = _currentTime;
      return true;
    }
    return false;
  }

  void _handlePeak(double time) {
    _peakTimes.add(time);
    _peakTimes.removeWhere((t) => t < time - 60.0);

    if (_peakTimes.length >= 2) {
      final lastRR = _peakTimes.last - _peakTimes[_peakTimes.length - 2];
      _rrIntervals.add(lastRR);
      if (_rrIntervals.length > 20) {
        _rrIntervals.removeAt(0);
      }
    }
  }

  void _updateAlarms() {
    final lastPeak = _peakTimes.isEmpty
        ? (_firstSampleTime ?? _currentTime)
        : _peakTimes.last;
    _asystoleAlarm = (_currentTime - lastPeak) >= 4.0;

    if (_rrIntervals.length >= 5) {
      _bradycardiaAlarm = _rrIntervals
          .skip(_rrIntervals.length - 5)
          .every((interval) => interval > 1.5);
    } else {
      _bradycardiaAlarm = false;
    }

    if (_rrIntervals.length >= 17) {
      _tachycardiaAlarm = _rrIntervals
          .skip(_rrIntervals.length - 17)
          .every((interval) => interval < 60.0 / 140.0);
    } else {
      _tachycardiaAlarm = false;
    }
  }

  bool get asystoleAlarm => _asystoleAlarm;
  bool get bradycardiaAlarm => _bradycardiaAlarm;
  bool get tachycardiaAlarm => _tachycardiaAlarm;

  /// Current heart rate in beats per minute, calculated from recent RR intervals.
  int get heartRate {
    if (_rrIntervals.isNotEmpty) {
      final startIndex = _rrIntervals.length > 5 ? _rrIntervals.length - 5 : 0;
      final recentIntervals = _rrIntervals.skip(startIndex);
      final averageRR =
          recentIntervals.reduce((sum, interval) => sum + interval) /
          recentIntervals.length;
      if (averageRR <= 0) return 0;
      return (60.0 / averageRR).round();
    }

    if (_peakTimes.length >= 2) {
      final duration = _peakTimes.last - _peakTimes.first;
      if (duration <= 0) return 0;
      return ((_peakTimes.length - 1) * 60.0 / duration).round();
    }

    return 0;
  }

  Set<HeartAlarmType> get activeAlarms => {
    if (_asystoleAlarm) HeartAlarmType.asystole,
    if (_bradycardiaAlarm) HeartAlarmType.bradycardia,
    if (_tachycardiaAlarm) HeartAlarmType.tachycardia,
  };

  void reset() {
    _currentTime = 0.0;
    _lastPeakTime = 0.0;
    _firstSampleTime = null;
    _peakTimes.clear();
    _rrIntervals.clear();
    _asystoleAlarm = false;
    _bradycardiaAlarm = false;
    _tachycardiaAlarm = false;
  }
}
