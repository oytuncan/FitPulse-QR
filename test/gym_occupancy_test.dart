import 'package:fitpulse_qr/features/gate_entry/model/gym_occupancy.dart';
import 'package:flutter_test/flutter_test.dart';

GymOccupancy _gym(int active, {int capacity = 100}) =>
    GymOccupancy(name: 'Test', capacity: capacity, activeCount: active);

void main() {
  group('OccupancyLevel', () {
    test('yüzde sınırları', () {
      expect(OccupancyLevel.fromPercent(0), OccupancyLevel.quiet);
      expect(OccupancyLevel.fromPercent(49), OccupancyLevel.quiet);
      expect(OccupancyLevel.fromPercent(50), OccupancyLevel.moderate);
      expect(OccupancyLevel.fromPercent(79), OccupancyLevel.moderate);
      expect(OccupancyLevel.fromPercent(80), OccupancyLevel.busy);
      expect(OccupancyLevel.fromPercent(120), OccupancyLevel.busy);
    });

    test('salon seviyesi yuvarlanmış yüzdeden gelir', () {
      expect(_gym(12, capacity: 40).level, OccupancyLevel.quiet); // %30
      expect(_gym(25, capacity: 40).level, OccupancyLevel.moderate); // %63
      expect(_gym(40, capacity: 40).level, OccupancyLevel.busy); // %100
      expect(_gym(5, capacity: 0).level, OccupancyLevel.quiet); // kapasite yok
    });
  });
}
