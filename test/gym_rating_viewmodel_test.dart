import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitpulse_qr/features/gym_rating/repository/gym_rating_repository.dart';
import 'package:fitpulse_qr/features/gym_rating/viewmodel/gym_rating_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Firestore'suz sahte repository: akışı testten besleriz, yazmaları kaydederiz.
class _FakeRatingRepository implements GymRatingRepository {
  final ratings = StreamController<Map<String, int>>(sync: true);
  final writes = <({String gymId, String userId, int stars})>[];
  Object? writeError;

  @override
  Stream<Map<String, int>> watchRatings(String gymId) => ratings.stream;

  @override
  Future<void> setRating({
    required String gymId,
    required String userId,
    required int stars,
  }) async {
    if (writeError case final error?) throw error;
    writes.add((gymId: gymId, userId: userId, stars: stars));
  }
}

void main() {
  late _FakeRatingRepository repo;
  late GymRatingViewModel vm;

  setUp(() {
    repo = _FakeRatingRepository();
    vm = GymRatingViewModel(repository: repo, userId: 'ben');
  });

  tearDown(() => vm.dispose());

  group('canlı puanlar', () {
    test('veri gelene kadar yükleniyor', () {
      expect(vm.isLoading, isTrue);
    });

    test('özet ve kendi puanım akıştan hesaplanır', () {
      repo.ratings.add({'ben': 4, 'diger': 5});

      expect(vm.isLoading, isFalse);
      expect(vm.summary.count, 2);
      expect(vm.summary.average, 4.5);
      expect(vm.myStars, 4);
    });

    test('puan vermediysem kendi puanım yok', () {
      repo.ratings.add({'diger': 3});
      expect(vm.myStars, isNull);
    });

    test('akış hatası mesaja çevrilir', () {
      repo.ratings.addError(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, contains('İnternet'));
    });
  });

  group('rate', () {
    test('ana salona, kendi adıma yazar', () async {
      repo.ratings.add({});
      expect(await vm.rate(5), isNull);
      expect(repo.writes, [(gymId: 'main', userId: 'ben', stars: 5)]);
    });

    test('aynı puanı tekrar yazmaz', () async {
      repo.ratings.add({'ben': 4});
      expect(await vm.rate(4), isNull);
      expect(repo.writes, isEmpty);
    });

    test('geçersiz yıldız yazılmaz', () async {
      repo.ratings.add({});
      await vm.rate(0);
      await vm.rate(6);
      expect(repo.writes, isEmpty);
    });

    test('izin hatasında salona giriş yapılması istenir', () async {
      repo.ratings.add({});
      repo.writeError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
      expect(await vm.rate(3), contains('turnike QR'));
    });
  });
}
