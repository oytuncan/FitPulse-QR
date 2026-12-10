import 'package:fitpulse_qr/features/machines/model/one_rep_max.dart';
import 'package:fitpulse_qr/features/machines/model/pr_entry.dart';
import 'package:flutter_test/flutter_test.dart';

PrEntry entry(double kg, int reps, {DateTime? at}) => PrEntry(
      weightKg: kg,
      sets: 3,
      reps: reps,
      createdAt: at ?? DateTime(2026, 12, 10),
    );

void main() {
  group('estimateOneRepMax', () {
    test('tek tekrarda kilonun kendisi', () {
      expect(estimateOneRepMax(100, 1), 100);
    });

    test('Epley: kilo × (1 + tekrar / 30)', () {
      expect(estimateOneRepMax(80, 6), 96); // 80 × 1,2
      expect(estimateOneRepMax(60, 10), 80); // 60 × 1,333…
    });

    test('0,5 kg\'a yuvarlanır', () {
      // 82,5 × (1 + 8/30) = 104,5
      expect(estimateOneRepMax(82.5, 8), 104.5);
      // 70 × (1 + 7/30) = 86,33… -> 86,5
      expect(estimateOneRepMax(70, 7), 86.5);
    });
  });

  group('PrEntry.best', () {
    test('boş listede null', () {
      expect(PrEntry.best([]), isNull);
    });

    test('kiloya değil tahmini 1RM\'e bakar', () {
      final heavy = entry(85, 1); // 1RM 85
      final moreReps = entry(80, 10); // 1RM 106,5
      expect(PrEntry.best([heavy, moreReps]), same(moreReps));
    });

    test('1RM eşitse ilk ulaşılan kayıt rekor sayılır', () {
      final first = entry(100, 1, at: DateTime(2026, 12, 1));
      final later = entry(100, 1, at: DateTime(2026, 12, 5));
      expect(PrEntry.best([later, first]), same(first));
    });
  });
}
