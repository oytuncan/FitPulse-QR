/// Tahmini 1 tekrar maksimumu (1RM): bir kerede kaldırılabilecek en yüksek
/// kilo. Epley formülü kullanılır: kilo × (1 + tekrar / 30).
///
/// Tek tekrarda tahmin yapılmaz, kilonun kendisi döner. Sonuç salondaki
/// plakalara uysun diye 0,5 kg'a yuvarlanır.
double estimateOneRepMax(double weightKg, int reps) {
  if (reps <= 1) return weightKg;
  final estimate = weightKg * (1 + reps / 30);
  return (estimate * 2).round() / 2;
}
