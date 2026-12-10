import 'one_rep_max.dart';

/// Bir makinedeki tek bir antrenman kaydı (ekranda gösterilen hali).
class PrEntry {
  const PrEntry({
    required this.weightKg,
    required this.sets,
    required this.reps,
    required this.createdAt,
  });

  final double weightKg;
  final int sets;

  /// Set başına tekrar.
  final int reps;
  final DateTime createdAt;

  /// Bu kayda göre tahmini 1 tekrar maksimumu.
  double get oneRepMax => estimateOneRepMax(weightKg, reps);

  /// Tahmini 1RM'i en yüksek kayıt; liste boşsa null. 1RM eşitse ilk
  /// ulaşılan kayıt rekor sayılır.
  static PrEntry? best(Iterable<PrEntry> entries) {
    PrEntry? best;
    for (final e in entries) {
      if (best == null ||
          e.oneRepMax > best.oneRepMax ||
          (e.oneRepMax == best.oneRepMax &&
              e.createdAt.isBefore(best.createdAt))) {
        best = e;
      }
    }
    return best;
  }
}
