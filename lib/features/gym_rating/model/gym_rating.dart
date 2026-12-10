/// Salon değerlendirmesi: üyeler salonu 1-5 yıldızla puanlar.
/// (Mağaza puanıyla karışmasın diye burada "yıldız" denir.)
library;

const int minStars = 1;
const int maxStars = 5;

bool isValidStars(int stars) => stars >= minStars && stars <= maxStars;

/// `gyms/{gymId}/ratings/{uid}` belgesindeki yıldız sayısı.
/// Alan yoksa, tam sayı değilse ya da 1-5 dışındaysa null.
int? starsFromMap(Map<String, dynamic>? data) {
  final value = data?['stars'];
  return value is int && isValidStars(value) ? value : null;
}

/// Tüm üyelerin puanlarından hesaplanan özet.
class GymRatingSummary {
  const GymRatingSummary({required this.count, required this.average});

  factory GymRatingSummary.fromStars(Iterable<int> stars) {
    final list = stars.toList();
    if (list.isEmpty) return const GymRatingSummary(count: 0, average: null);
    final total = list.fold<int>(0, (sum, s) => sum + s);
    return GymRatingSummary(count: list.length, average: total / list.length);
  }

  final int count;

  /// Hiç puan yoksa null.
  final double? average;

  /// Tek ondalık, virgüllü: "4,3", "4,0". Puan yoksa null.
  String? get averageText {
    final avg = average;
    if (avg == null) return null;
    final rounded = (avg * 10).round() / 10;
    return rounded.toStringAsFixed(1).replaceAll('.', ',');
  }
}

enum StarFill { full, half, empty }

/// Özet satırındaki [position]. yıldızın (1-5) görünümü.
/// Ortalama en yakın yarıma yuvarlanır: 4,3 -> 4,5 -> dört dolu, bir yarım.
StarFill starFillAt(double average, int position) {
  final rounded = (average * 2).round() / 2;
  if (rounded >= position) return StarFill.full;
  if (rounded >= position - 0.5) return StarFill.half;
  return StarFill.empty;
}
