import 'package:flutter/foundation.dart';

import '../model/machine.dart';
import '../model/one_rep_max.dart';
import '../model/pr_entry.dart';
import '../repository/pr_repository.dart';

/// Makine detay ekranının durumu: rekor, geçmiş ve kayıt girişi.
class MachineDetailViewModel extends ChangeNotifier {
  MachineDetailViewModel({
    required PrRepository repository,
    required this.userId,
    required this.machine,
  }) : _repo = repository;

  final PrRepository _repo;
  final String userId;
  final Machine machine;

  /// Set ve tekrar için kabul edilen aralıklar. 30 tekrarın üstünde
  /// 1RM tahmini anlamını yitirir.
  static const maxSets = 10;
  static const maxReps = 30;

  List<PrEntry> history = [];

  /// Tahmini 1RM'i en yüksek kayıt; kayıt yoksa null.
  PrEntry? best;
  bool isLoading = true;
  bool isSaving = false;

  /// Alanların altında gösterilen hatalar (null = hata yok).
  String? weightError;
  String? setsError;
  String? repsError;

  bool get hasInputError =>
      weightError != null || setsError != null || repsError != null;

  Future<void> load() async {
    await _refresh();
    isLoading = false;
    notifyListeners();
  }

  /// Girdileri doğrular ve kaydeder. Kullanıcıya gösterilecek mesajı
  /// döndürür; girdi geçersizse null döner (hatalar alanlarda gösterilir).
  Future<String?> save({
    required String weight,
    required String sets,
    required String reps,
  }) async {
    final weightResult = parseWeight(weight);
    final setsResult = parseSets(sets);
    final repsResult = parseReps(reps);
    weightError = weightResult.error;
    setsError = setsResult.error;
    repsError = repsResult.error;
    if (hasInputError) {
      notifyListeners();
      return null;
    }

    final weightKg = weightResult.value!;
    final repCount = repsResult.value!;
    final previousBest = best?.oneRepMax;

    isSaving = true;
    notifyListeners();
    try {
      await _repo.addRecord(
        userId: userId,
        machineId: machine.id,
        weightKg: weightKg,
        sets: setsResult.value!,
        reps: repCount,
      );
      await _refresh();
    } catch (_) {
      return 'Kayıt sırasında bir hata oluştu.';
    } finally {
      isSaving = false;
      notifyListeners();
    }

    // Sadece mevcut rekorun üstündeyse "Yeni rekor!"
    final oneRepMax = estimateOneRepMax(weightKg, repCount);
    final isNewRecord = previousBest != null && oneRepMax > previousBest;
    return isNewRecord ? 'Yeni rekor!' : 'Kaydedildi.';
  }

  // Ekran, veritabanı cevabı gelmeden kapanırsa hata vermemek için.
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _refresh() async {
    history = await _repo.getHistory(userId: userId, machineId: machine.id);
    best = PrEntry.best(history);
  }

  // ---- Doğrulama (UI'dan bağımsız, statik) ----

  // Virgül veya nokta ile ondalık: 80, 82,5, 82.5. Eksi işareti de kabul
  // edilir ki negatif değere özel hata gösterebilelim.
  static final _numberPattern = RegExp(r'^-?\d+([.,]\d+)?$');

  /// Kilo girdisini doğrular; ya değer ya da Türkçe hata döner.
  static ({double? value, String? error}) parseWeight(String input) {
    final text = input.trim();
    if (text.isEmpty) {
      return (value: null, error: 'Lütfen bir kilo değeri gir.');
    }
    if (!_numberPattern.hasMatch(text)) {
      return (value: null, error: 'Geçerli bir sayı gir (örn. 82,5).');
    }

    final value = double.parse(text.replaceAll(',', '.'));
    if (value <= 0) {
      return (value: null, error: 'Kilo sıfırdan büyük olmalı.');
    }
    return (value: value, error: null);
  }

  static ({int? value, String? error}) parseSets(String input) =>
      _parseCount(input, label: 'Set', max: maxSets);

  static ({int? value, String? error}) parseReps(String input) =>
      _parseCount(input, label: 'Tekrar', max: maxReps);

  static ({int? value, String? error}) _parseCount(
    String input, {
    required String label,
    required int max,
  }) {
    final text = input.trim();
    if (text.isEmpty) return (value: null, error: '$label gir.');
    final value = int.tryParse(text);
    if (value == null) return (value: null, error: 'Tam sayı gir.');
    if (value < 1 || value > max) {
      return (value: null, error: '1 ile $max arası.');
    }
    return (value: value, error: null);
  }
}
