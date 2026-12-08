import 'package:fitpulse_qr/features/machines/viewmodel/machine_scan_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MachineScanViewModel vm;

  setUp(() => vm = MachineScanViewModel());

  test('geçerli kod ValidScan döner', () {
    final result = vm.handleScan('fitpulse:machine:leg-press');

    expect(result, isA<ValidScan>());
    expect((result as ValidScan).machine.id, 'leg-press');
  });

  test('boş ya da null okuma yok sayılır', () {
    expect(vm.handleScan(null), isA<IgnoredScan>());
    expect(vm.handleScan(''), isA<IgnoredScan>());
  });

  test('geçerli okumadan sonra resume çağrılana kadar her şey yok sayılır',
      () {
    vm.handleScan('fitpulse:machine:leg-press');

    expect(vm.handleScan('fitpulse:machine:leg-press'), isA<IgnoredScan>());
    expect(vm.handleScan('fitpulse:machine:pec-deck'), isA<IgnoredScan>());

    vm.resume();
    expect(vm.handleScan('fitpulse:machine:pec-deck'), isA<ValidScan>());
  });

  test('aynı geçersiz kod kısa sürede tekrar gelirse bir kez bildirilir', () {
    expect(vm.handleScan('rastgele'), isA<InvalidScan>());
    expect(vm.handleScan('rastgele'), isA<IgnoredScan>());
    expect(vm.handleScan('baska-kod'), isA<InvalidScan>());
  });
}
