import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/gym_rating.dart';

/// Salon değerlendirmeleri için Firestore erişimi.
///
/// Koleksiyon: `gyms/{gymId}/ratings/{uid}`: stars (1-5), updatedAt.
/// Belge kimliği uid olduğu için her üyenin tek bir puanı vardır.
class GymRatingRepository {
  GymRatingRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _ratings(String gymId) =>
      _db.collection('gyms').doc(gymId).collection('ratings');

  /// Salonun tüm puanlarını canlı dinler: uid -> yıldız.
  /// Bozuk belgeler atlanır.
  Stream<Map<String, int>> watchRatings(String gymId) {
    return _ratings(gymId).snapshots().map(
      (query) => {
        for (final doc in query.docs) doc.id: ?starsFromMap(doc.data()),
      },
    );
  }

  /// Üyenin puanını yazar (varsa üzerine). Kurallar yalnızca bu iki alana
  /// izin verdiği için merge kullanılmaz.
  Future<void> setRating({
    required String gymId,
    required String userId,
    required int stars,
  }) {
    return _ratings(gymId)
        .doc(userId)
        .set({'stars': stars, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
