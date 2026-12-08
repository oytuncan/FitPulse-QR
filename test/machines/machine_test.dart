import 'package:fitpulse_qr/features/machines/model/machine.dart';
import 'package:fitpulse_qr/features/machines/model/machine_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Machine.fromQr', () {
    test('geçerli QR içeriğinden makine oluşturur', () {
      final machine = Machine.fromQr('fitpulse:machine:bench-press');

      expect(machine, isNotNull);
      expect(machine!.id, 'bench-press');
    });

    test('baştaki ve sondaki boşlukları yok sayar', () {
      expect(Machine.fromQr('  fitpulse:machine:leg-press \n')?.id,
          'leg-press');
    });

    test('ön eki yanlış olan kodu reddeder', () {
      expect(Machine.fromQr('https://example.com'), isNull);
      expect(Machine.fromQr('fitpulse:gate:entry'), isNull);
      expect(Machine.fromQr('machine:bench-press'), isNull);
    });

    test('boş ya da geçersiz karakterli id\'yi reddeder', () {
      expect(Machine.fromQr('fitpulse:machine:'), isNull);
      expect(Machine.fromQr('fitpulse:machine:bench press'), isNull);
      expect(Machine.fromQr('fitpulse:machine:../etc'), isNull);
    });
  });

  group('Machine.fromId', () {
    test('katalogdaki makinenin adını ve rehberini kullanır', () {
      final machine = Machine.fromId('lat-pulldown');

      expect(machine.name, 'Lat Pulldown');
      expect(machine.guide, isNotNull);
      expect(machine.guide!.steps, isNotEmpty);
    });

    test('katalog araması büyük/küçük harfe duyarsızdır', () {
      expect(Machine.fromId('Bench-Press').guide, isNotNull);
    });

    test('katalogda olmayan makinenin adını id\'den üretir', () {
      final machine = Machine.fromId('cable_crossover-v2');

      expect(machine.name, 'Cable Crossover V2');
      expect(machine.guide, isNull);
    });
  });

  group('MachineCatalog', () {
    final validId = RegExp(r'^[a-z0-9-]+$');

    for (final MapEntry(key: id, value: entry)
        in MachineCatalog.entries.entries) {
      test('$id kaydı eksiksiz ve QR ile okunabilir', () {
        expect(validId.hasMatch(id), isTrue,
            reason: 'id küçük harf, rakam ve tire içermeli');
        expect(Machine.fromQr('fitpulse:machine:$id')?.guide, isNotNull);

        expect(entry.name.trim(), isNotEmpty);
        expect(entry.guide.targetMuscles, isNotEmpty);
        expect(entry.guide.steps, isNotEmpty);
        expect(entry.guide.commonMistakes, isNotEmpty);
      });
    }
  });
}
