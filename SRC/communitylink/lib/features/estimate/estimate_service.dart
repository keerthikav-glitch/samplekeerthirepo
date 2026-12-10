import '../../data/models/models.dart';

class EstimateResult {
  const EstimateResult({
    required this.registered,
    required this.historicalAverage,
    required this.sampleCount,
    required this.turnoutRate,
    required this.baseline,
    required this.suggestedServings,
    required this.bufferPercent,
  });

  final int registered;
  final int? historicalAverage;
  final int sampleCount;
  final double? turnoutRate;
  final int baseline;
  final int suggestedServings;
  final double bufferPercent;

  bool get hasHistory => sampleCount > 0;
}

class EstimateService {
  EstimateService._();

  /// Estimates meals from current registrations, recent attendance for the
  /// same meal type, and a safety buffer.
  static EstimateResult calculate({
    required int registered,
    required List<AttendanceSample> history,
    required double bufferPercent,
  }) {
    final safeBuffer = bufferPercent.clamp(0, 100).toDouble();

    double? averageActual;
    if (history.isNotEmpty) {
      final total = history.fold<int>(
        0,
        (sum, sample) => sum + sample.actualCount,
      );
      averageActual = total / history.length;
    }

    final turnoutSamples = history
        .where((sample) => sample.registeredSnapshot > 0)
        .toList();
    double? turnoutRate;
    if (turnoutSamples.isNotEmpty) {
      final totalTurnout = turnoutSamples.fold<double>(
        0,
        (sum, sample) =>
            sum + (sample.actualCount / sample.registeredSnapshot),
      );
      turnoutRate = totalTurnout / turnoutSamples.length;
    }

    final baseline = averageActual == null
        ? registered
        : (registered > averageActual.round()
              ? registered
              : averageActual.round());

    final suggested = baseline <= 0
        ? 0
        : ((baseline * (100 + safeBuffer)) / 100).ceil();

    return EstimateResult(
      registered: registered,
      historicalAverage: averageActual?.round(),
      sampleCount: history.length,
      turnoutRate: turnoutRate,
      baseline: baseline,
      suggestedServings: suggested,
      bufferPercent: safeBuffer,
    );
  }
}
