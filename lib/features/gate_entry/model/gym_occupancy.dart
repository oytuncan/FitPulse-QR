/// Şimdilik tek salon var: Firestore'daki `gyms/main` belgesi.
const String mainGymId = 'main';

/// Doluluk seviyesi; ekranda yeşil / sarı / kırmızı olarak gösterilir.
enum OccupancyLevel {
  quiet('Sakin'),
  moderate('Orta Yoğun'),
  busy('Yoğun');

  const OccupancyLevel(this.label);

  /// Ekranda gösterilen Türkçe ad.
  final String label;

  /// Bu yüzdeden itibaren "Orta Yoğun".
  static const moderateFrom = 50;

  /// Bu yüzdeden itibaren "Yoğun".
  static const busyFrom = 80;

  static OccupancyLevel fromPercent(int percent) {
    if (percent >= busyFrom) return busy;
    if (percent >= moderateFrom) return moderate;
    return quiet;
  }
}

/// Bir salonun anlık doluluk bilgisi (`gyms/<id>` belgesi).
class GymOccupancy {
  const GymOccupancy({
    required this.name,
    required this.capacity,
    required this.activeCount,
  });

  final String name;
  final int capacity;
  final int activeCount;

  /// Doluluk yüzdesi, en yakın tam sayıya yuvarlanmış.
  int get percent => capacity <= 0 ? 0 : (activeCount / capacity * 100).round();

  bool get isFull => activeCount >= capacity;

  OccupancyLevel get level => OccupancyLevel.fromPercent(percent);

  /// Belge verisini okur; alanlar eksik ya da hatalıysa null döndürür.
  static GymOccupancy? tryParse(Map<String, dynamic>? data) {
    final capacity = data?['capacity'];
    final activeCount = data?['activeCount'];
    if (capacity is! num || activeCount is! num) return null;

    return GymOccupancy(
      name: data?['name'] as String? ?? '',
      capacity: capacity.toInt(),
      activeCount: activeCount.toInt(),
    );
  }
}
