import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/utils/firestore_error_message.dart';
import '../../gate_entry/model/gym_occupancy.dart';
import '../model/gym_rating.dart';
import '../repository/gym_rating_repository.dart';

/// Ana Sayfa'daki "Salon Değerlendirmesi" kartının canlı durumu:
/// salonun ortalama puanı ve kullanıcının kendi verdiği yıldız.
class GymRatingViewModel extends ChangeNotifier {
  GymRatingViewModel({
    required GymRatingRepository repository,
    required this.userId,
    this.gymId = mainGymId,
  }) : _repo = repository {
    _subscription = _repo
        .watchRatings(gymId)
        .listen(
          (ratings) {
            summary = GymRatingSummary.fromStars(ratings.values);
            myStars = ratings[userId];
            _hasData = true;
            errorMessage = null;
            notifyListeners();
          },
          // Hata akışı kapatmaz; bağlantı gelince yeni veriyle düzelir.
          onError: (Object e) {
            errorMessage = firestoreErrorMessage(
              e,
              notFound: 'Salon bilgisi bulunamadı.',
            );
            notifyListeners();
          },
        );
  }

  final GymRatingRepository _repo;
  final String userId;
  final String gymId;
  late final StreamSubscription<Map<String, int>> _subscription;

  bool _hasData = false;
  GymRatingSummary summary = const GymRatingSummary(count: 0, average: null);

  /// Kullanıcının verdiği yıldız; henüz puanlamadıysa null.
  int? myStars;
  String? errorMessage;

  bool get isLoading => !_hasData && errorMessage == null;

  /// Kullanıcının puanını kaydeder. Başarılıysa null, değilse Türkçe hata döner.
  /// Yeni değer yerel önbellek sayesinde ekranda hemen görünür.
  Future<String?> rate(int stars) async {
    if (!isValidStars(stars) || stars == myStars) return null;
    try {
      await _repo.setRating(gymId: gymId, userId: userId, stars: stars);
      return null;
    } catch (e) {
      // Kurallar yalnızca salona en az bir kez girmiş üyelere izin verir.
      if (e is FirebaseException && e.code == 'permission-denied') {
        return 'Puan vermek için önce salon girişindeki turnike QR\'ını okut.';
      }
      return firestoreErrorMessage(e);
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
