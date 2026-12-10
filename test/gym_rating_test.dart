import 'package:fitpulse_qr/features/gym_rating/model/gym_rating.dart';
import 'package:flutter_test/flutter_test.dart';

List<StarFill> _fills(double average) => [
  for (var i = 1; i <= maxStars; i++) starFillAt(average, i),
];

void main() {
  group('GymRatingSummary.fromStars', () {
    test('puan yoksa ortalama yok', () {
      final summary = GymRatingSummary.fromStars(const []);
      expect(summary.count, 0);
      expect(summary.average, isNull);
      expect(summary.averageText, isNull);
    });

    test('ortalama tek ondalığa yuvarlanır, virgülle yazılır', () {
      final summary = GymRatingSummary.fromStars(const [5, 4, 4]);
      expect(summary.count, 3);
      expect(summary.average, closeTo(4.333, 0.001));
      expect(summary.averageText, '4,3');
    });

    test('tam sayı ortalama da ondalıklı yazılır', () {
      expect(GymRatingSummary.fromStars(const [4]).averageText, '4,0');
    });

    test('yukarı yuvarlama', () {
      expect(GymRatingSummary.fromStars(const [5, 5, 4]).averageText, '4,7');
    });
  });

  group('isValidStars', () {
    test('yalnızca 1-5 arası geçerli', () {
      expect(isValidStars(0), isFalse);
      expect(isValidStars(1), isTrue);
      expect(isValidStars(5), isTrue);
      expect(isValidStars(6), isFalse);
    });
  });

  group('starsFromMap', () {
    test('geçerli yıldız okunur', () {
      expect(starsFromMap({'stars': 3}), 3);
    });

    test('bozuk ya da eksik belge atlanır', () {
      expect(starsFromMap(null), isNull);
      expect(starsFromMap({}), isNull);
      expect(starsFromMap({'stars': 0}), isNull);
      expect(starsFromMap({'stars': 6}), isNull);
      expect(starsFromMap({'stars': '3'}), isNull);
    });
  });

  group('starFillAt', () {
    test('ortalama en yakın yarıma yuvarlanır', () {
      expect(_fills(4.3), [
        StarFill.full,
        StarFill.full,
        StarFill.full,
        StarFill.full,
        StarFill.half,
      ]);
      expect(_fills(4.2), [
        StarFill.full,
        StarFill.full,
        StarFill.full,
        StarFill.full,
        StarFill.empty,
      ]);
    });

    test('tam puan hepsi dolu', () {
      expect(_fills(5.0), List.filled(5, StarFill.full));
    });
  });
}
