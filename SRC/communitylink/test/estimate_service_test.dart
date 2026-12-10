import 'package:communitylink/data/models/models.dart';
import 'package:communitylink/features/estimate/estimate_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EstimateService', () {
    test('uses registrations when there is no history', () {
      final result = EstimateService.calculate(
        registered: 38,
        history: const [],
        bufferPercent: 10,
      );

      expect(result.baseline, 38);
      expect(result.suggestedServings, 42);
      expect(result.historicalAverage, isNull);
      expect(result.hasHistory, isFalse);
    });

    test('uses higher historical attendance when it exceeds registrations', () {
      final result = EstimateService.calculate(
        registered: 40,
        history: const [
          AttendanceSample(actualCount: 52, registeredSnapshot: 50),
          AttendanceSample(actualCount: 48, registeredSnapshot: 50),
        ],
        bufferPercent: 10,
      );

      expect(result.historicalAverage, 50);
      expect(result.baseline, 50);
      expect(result.suggestedServings, 55);
    });

    test('uses registrations when they exceed historical attendance', () {
      final result = EstimateService.calculate(
        registered: 100,
        history: const [
          AttendanceSample(actualCount: 80, registeredSnapshot: 80),
        ],
        bufferPercent: 10,
      );

      expect(result.baseline, 100);
      expect(result.suggestedServings, 110);
    });

    test('rounds the buffered quantity up', () {
      final result = EstimateService.calculate(
        registered: 37,
        history: const [],
        bufferPercent: 10,
      );

      expect(result.suggestedServings, 41);
    });

    test('supports a zero buffer', () {
      final result = EstimateService.calculate(
        registered: 40,
        history: const [],
        bufferPercent: 0,
      );

      expect(result.suggestedServings, 40);
    });

    test('returns zero when there are no registrations or history', () {
      final result = EstimateService.calculate(
        registered: 0,
        history: const [],
        bufferPercent: 10,
      );

      expect(result.baseline, 0);
      expect(result.suggestedServings, 0);
    });

    test('calculates the average turnout rate', () {
      final result = EstimateService.calculate(
        registered: 40,
        history: const [
          AttendanceSample(actualCount: 42, registeredSnapshot: 45),
          AttendanceSample(actualCount: 38, registeredSnapshot: 40),
        ],
        bufferPercent: 10,
      );

      expect(result.turnoutRate, closeTo(0.9417, 0.001));
    });

    test('ignores samples without a registration snapshot for turnout', () {
      final result = EstimateService.calculate(
        registered: 10,
        history: const [
          AttendanceSample(actualCount: 12, registeredSnapshot: 10),
          AttendanceSample(actualCount: 5, registeredSnapshot: 0),
        ],
        bufferPercent: 10,
      );

      expect(result.turnoutRate, closeTo(1.2, 0.001));
    });

    test('clamps negative buffers to zero', () {
      final result = EstimateService.calculate(
        registered: 20,
        history: const [],
        bufferPercent: -10,
      );

      expect(result.bufferPercent, 0);
      expect(result.suggestedServings, 20);
    });
  });
}
