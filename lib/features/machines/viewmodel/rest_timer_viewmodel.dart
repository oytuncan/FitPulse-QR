import 'dart:async';

import 'package:flutter/foundation.dart';

/// Setler arası dinlenme sayacı.
///
/// Kalan süre her saniye bir azaltılmaz, bitiş anından hesaplanır. Böylece
/// uygulama bir süre arka planda kalsa bile süre kaymaz.
class RestTimerViewModel extends ChangeNotifier {
  RestTimerViewModel({this.onFinished, DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  /// Sayaç kendiliğinden bitince çağrılır (durdurulunca çağrılmaz).
  final VoidCallback? onFinished;

  final DateTime Function() _now;

  /// Seçilebilen dinlenme süreleri (saniye).
  static const presets = [60, 90, 120];

  int selectedSeconds = 90;
  Duration remaining = const Duration(seconds: 90);

  DateTime? _endsAt;
  Timer? _ticker;

  bool get isRunning => _endsAt != null;

  /// Geçen sürenin oranı: 0 (yeni başladı) ile 1 (bitti) arası.
  double get progress =>
      1 - remaining.inMilliseconds / (selectedSeconds * 1000);

  /// Süreyi değiştirir. Sayaç çalışırken yok sayılır.
  void select(int seconds) {
    if (isRunning) return;
    selectedSeconds = seconds;
    remaining = Duration(seconds: seconds);
    notifyListeners();
  }

  void start() {
    if (isRunning) return;
    _endsAt = _now().add(Duration(seconds: selectedSeconds));
    remaining = Duration(seconds: selectedSeconds);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  /// Sayacı durdurur ve seçili süreye sıfırlar.
  void cancel() {
    _reset();
    notifyListeners();
  }

  /// Kalan süreyi saate göre günceller; süre dolduysa sayacı bitirir.
  @visibleForTesting
  void tick() {
    final endsAt = _endsAt;
    if (endsAt == null) return;

    final left = endsAt.difference(_now());
    if (left > Duration.zero) {
      // Yukarı yuvarla: süre bitmeden ekranda 0:00 görünmesin.
      remaining = Duration(seconds: (left.inMilliseconds / 1000).ceil());
      notifyListeners();
      return;
    }

    _reset();
    notifyListeners();
    onFinished?.call();
  }

  void _reset() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    remaining = Duration(seconds: selectedSeconds);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
