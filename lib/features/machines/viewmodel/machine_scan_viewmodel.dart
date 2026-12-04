import '../../gate_entry/model/gate_qr.dart';
import '../model/machine.dart';

/// Bir QR okumasının sonucu.
sealed class ScanResult {
  const ScanResult();
}

class ValidScan extends ScanResult {
  const ValidScan(this.machine);
  final Machine machine;
}

/// Turnike QR'ı okundu: makine detayı yerine giriş/çıkış akışı.
class GateScan extends ScanResult {
  const GateScan(this.gate);
  final GateQr gate;
}

/// QR formatı doğru ama makine katalogda tanımlı değil.
class UnknownMachineScan extends ScanResult {
  const UnknownMachineScan();
}

class InvalidScan extends ScanResult {
  const InvalidScan();
}

/// Yok sayılacak okuma (meşgulken ya da aynı geçersiz kod tekrar gelince).
class IgnoredScan extends ScanResult {
  const IgnoredScan();
}

/// QR okuma mantığı. Ekranı yeniden çizmesi gereken bir durum tutmadığı için
/// ChangeNotifier değil; ekranın State'i sahiplenir.
class MachineScanViewModel {
  bool _isBusy = false;
  String? _lastRejected;
  DateTime _lastRejectedAt = DateTime(0);

  static const _rejectCooldown = Duration(seconds: 2);

  ScanResult handleScan(String? raw) {
    // Kamera aynı kodu saniyede birçok kez algılar; meşgulken hepsini yok say.
    if (_isBusy || raw == null || raw.isEmpty) return const IgnoredScan();

    final machine = Machine.fromQr(raw);
    if (machine != null) {
      // Katalogda olmayan makine için detay açılmaz, sadece mesaj gösterilir.
      if (!machine.isCataloged) {
        return _reject(raw, const UnknownMachineScan());
      }
      _isBusy = true;
      return ValidScan(machine);
    }

    final gate = GateQr.fromQr(raw);
    if (gate != null) {
      _isBusy = true;
      return GateScan(gate);
    }

    return _reject(raw, const InvalidScan());
  }

  /// Reddedilen kod kısa süre içinde tekrar gelirse mesajı tekrarlama.
  ScanResult _reject(String raw, ScanResult result) {
    final now = DateTime.now();
    if (raw == _lastRejected &&
        now.difference(_lastRejectedAt) < _rejectCooldown) {
      return const IgnoredScan();
    }
    _lastRejected = raw;
    _lastRejectedAt = now;
    return result;
  }

  /// Detay ekranından dönünce ya da turnike işlemi bitince yeni okumalara
  /// izin ver.
  void resume() {
    _isBusy = false;
  }
}
