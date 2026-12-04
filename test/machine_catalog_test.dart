import 'dart:io';

import 'package:fitpulse_qr/features/machines/model/machine.dart';
import 'package:fitpulse_qr/features/machines/model/machine_catalog.dart';
import 'package:fitpulse_qr/features/machines/viewmodel/machine_scan_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Makine kataloğu', () {
    test('her makinenin rehberi eksiksiz', () {
      final ids = machineCatalog.map((m) => m.id).toSet();
      expect(ids.length, machineCatalog.length, reason: 'id tekrar etmemeli');

      for (final m in machineCatalog) {
        expect(m.isCataloged, isTrue, reason: m.id);
        expect(m.steps.length, inInclusiveRange(3, 5), reason: m.id);
        expect(m.tips.length, inInclusiveRange(1, 2), reason: m.id);
        expect(m.gifAsset, 'assets/gifs/${m.id}.gif');
      }
    });

    test('rehber GIF dosyaları mevcut', () {
      // chest-press için GIF henüz yok; ekranda yer tutucu gösterilir.
      const gifsPending = {'chest-press'};
      final missing = [
        for (final m in machineCatalog)
          if (!gifsPending.contains(m.id) && !File(m.gifAsset).existsSync())
            m.gifAsset,
      ];
      expect(missing, isEmpty);
    });
  });

  group('Machine.fromQr', () {
    test('katalogdaki makine', () {
      final m = Machine.fromQr('fitpulse:machine:leg-press');
      expect(m?.name, 'Leg Press');
      expect(m?.muscleGroup, MuscleGroup.legs);
    });

    test('format doğru ama katalogda yok', () {
      final m = Machine.fromQr('fitpulse:machine:smith-machine');
      expect(m, isNotNull);
      expect(m!.isCataloged, isFalse);
      expect(m.name, 'Smith Machine');
    });

    test('geçersiz format', () {
      expect(Machine.fromQr('merhaba'), isNull);
      expect(Machine.fromQr('fitpulse:machine:'), isNull);
      expect(Machine.fromQr('fitpulse:machine:a b'), isNull);
    });
  });

  group('MachineScanViewModel', () {
    test('tanımsız makine ve geçersiz QR farklı sonuç verir', () {
      final vm = MachineScanViewModel();
      expect(
        vm.handleScan('fitpulse:machine:smith-machine'),
        isA<UnknownMachineScan>(),
      );
      expect(vm.handleScan('rastgele'), isA<InvalidScan>());
      expect(
        vm.handleScan('fitpulse:machine:bench-press'),
        isA<ValidScan>(),
      );
    });

    test('aynı tanımsız kod hemen tekrar gelirse yok sayılır', () {
      final vm = MachineScanViewModel();
      const raw = 'fitpulse:machine:smith-machine';
      expect(vm.handleScan(raw), isA<UnknownMachineScan>());
      expect(vm.handleScan(raw), isA<IgnoredScan>());
    });
  });
}
