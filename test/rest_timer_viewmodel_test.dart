import 'package:fitpulse_qr/core/utils/formatters.dart';
import 'package:fitpulse_qr/features/machines/viewmodel/rest_timer_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late int finishedCount;
  late RestTimerViewModel vm;

  setUp(() {
    now = DateTime(2026, 12, 9, 18);
    finishedCount = 0;
    vm = RestTimerViewModel(
      clock: () => now,
      onFinished: () => finishedCount++,
    );
  });

  tearDown(() => vm.dispose());

  void advance(Duration d) {
    now = now.add(d);
    vm.tick();
  }

  group('RestTimerViewModel', () {
    test('başlangıçta 90 sn seçili ve sayaç durmuş', () {
      expect(vm.isRunning, isFalse);
      expect(vm.selectedSeconds, 90);
      expect(vm.remaining, const Duration(seconds: 90));
    });

    test('süre seçimi kalan süreyi günceller', () {
      vm.select(60);
      expect(vm.selectedSeconds, 60);
      expect(vm.remaining, const Duration(seconds: 60));
    });

    test('çalışırken süre değiştirilemez', () {
      vm.start();
      vm.select(120);
      expect(vm.selectedSeconds, 90);
    });

    test('kalan süre saate göre azalır', () {
      vm.start();
      advance(const Duration(seconds: 30));

      expect(vm.isRunning, isTrue);
      expect(vm.remaining, const Duration(seconds: 60));
      expect(vm.progress, closeTo(1 / 3, 0.001));
    });

    test('kalan süre yukarı yuvarlanır, bitmeden 0:00 görünmez', () {
      vm.start();
      advance(const Duration(seconds: 89, milliseconds: 500));

      expect(vm.isRunning, isTrue);
      expect(vm.remaining, const Duration(seconds: 1));
    });

    test('süre dolunca durur, sıfırlanır ve bir kez haber verir', () {
      vm.start();
      advance(const Duration(seconds: 90));

      expect(vm.isRunning, isFalse);
      expect(vm.remaining, const Duration(seconds: 90));
      expect(finishedCount, 1);

      vm.tick();
      expect(finishedCount, 1);
    });

    test('uygulama arka plandayken süre geçtiyse ilk tikte biter', () {
      vm.start();
      advance(const Duration(minutes: 5));

      expect(vm.isRunning, isFalse);
      expect(finishedCount, 1);
    });

    test('durdurmak sıfırlar ve bitti bildirimi göndermez', () {
      vm.start();
      advance(const Duration(seconds: 20));
      vm.cancel();

      expect(vm.isRunning, isFalse);
      expect(vm.remaining, const Duration(seconds: 90));
      advance(const Duration(seconds: 90));
      expect(finishedCount, 0);
    });
  });

  group('formatCountdown', () {
    test('dakika:saniye biçimi', () {
      expect(formatCountdown(const Duration(seconds: 90)), '1:30');
      expect(formatCountdown(const Duration(seconds: 120)), '2:00');
      expect(formatCountdown(const Duration(seconds: 5)), '0:05');
    });
  });
}
