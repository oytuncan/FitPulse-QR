import 'package:drift/native.dart';
import 'package:fitpulse_qr/data/local/app_database.dart';
import 'package:fitpulse_qr/features/machines/model/machine.dart';
import 'package:fitpulse_qr/features/machines/repository/pr_repository.dart';
import 'package:fitpulse_qr/features/machines/viewmodel/machine_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late PrRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = PrRepository(db);
  });

  tearDown(() => db.close());

  Future<void> add(String machineId, double kg, {String userId = 'u1'}) =>
      repo.addRecord(userId: userId, machineId: machineId, weightKg: kg);

  group('PrRepository', () {
    test('kayıt yoksa en iyi kilo null ve geçmiş boştur', () async {
      expect(
          await repo.getBestWeight(userId: 'u1', machineId: 'leg-press'),
          isNull);
      expect(await repo.getHistory(userId: 'u1', machineId: 'leg-press'),
          isEmpty);
      expect(await repo.getPersonalRecords(userId: 'u1'), isEmpty);
    });

    test('en iyi kilo makinedeki en yüksek değerdir', () async {
      await add('leg-press', 100);
      await add('leg-press', 120.5);
      await add('leg-press', 110);

      expect(await repo.getBestWeight(userId: 'u1', machineId: 'leg-press'),
          120.5);
    });

    test('geçmiş yeniden eskiye sıralanır', () async {
      await add('bench-press', 60);
      await add('bench-press', 70);
      await add('bench-press', 65);

      final history =
          await repo.getHistory(userId: 'u1', machineId: 'bench-press');
      expect(history.map((e) => e.weightKg), [65, 70, 60]);
    });

    test('kullanıcıların kayıtları birbirine karışmaz', () async {
      await add('leg-press', 100, userId: 'u1');
      await add('leg-press', 200, userId: 'u2');

      expect(await repo.getBestWeight(userId: 'u1', machineId: 'leg-press'),
          100);
      expect(await repo.getHistory(userId: 'u2', machineId: 'leg-press'),
          hasLength(1));
    });

    test('rekor listesi makine başına tek satır, kiloya göre azalan',
        () async {
      await add('bench-press', 60);
      await add('leg-press', 150);
      await add('bench-press', 80);
      await add('leg-press', 140);

      final records = await repo.getPersonalRecords(userId: 'u1');

      expect(records.map((r) => r.machine.id), ['leg-press', 'bench-press']);
      expect(records.map((r) => r.weightKg), [150, 80]);
      // Katalogdaki makinelerin adı ve rehberi gelir.
      expect(records.first.machine.name, 'Leg Press');
      expect(records.first.machine.guide, isNotNull);
    });
  });

  group('MachineDetailViewModel.parseWeight', () {
    test('nokta ve virgüllü ondalıkları kabul eder', () {
      expect(MachineDetailViewModel.parseWeight('80').value, 80);
      expect(MachineDetailViewModel.parseWeight('82,5').value, 82.5);
      expect(MachineDetailViewModel.parseWeight(' 82.5 ').value, 82.5);
    });

    test('boş, sayı olmayan ve sıfır/negatif girdiyi reddeder', () {
      for (final input in ['', '   ', 'abc', '8,', '1.2.3', '0', '-5']) {
        final result = MachineDetailViewModel.parseWeight(input);
        expect(result.value, isNull, reason: '"$input" reddedilmeliydi');
        expect(result.error, isNotNull);
      }
    });
  });

  group('MachineDetailViewModel', () {
    test('ilk kayıt "Kaydedildi", rekoru geçen kayıt "Yeni rekor!" döner',
        () async {
      final vm = MachineDetailViewModel(
        repository: repo,
        userId: 'u1',
        machine: Machine.fromId('leg-press'),
      );
      await vm.load();

      expect(await vm.save('100'), 'Kaydedildi.');
      expect(await vm.save('90'), 'Kaydedildi.');
      expect(await vm.save('110'), 'Yeni rekor!');
      expect(vm.bestWeight, 110);
      expect(vm.history, hasLength(3));
    });

    test('geçersiz girdi kaydedilmez, hata inputError içinde', () async {
      final vm = MachineDetailViewModel(
        repository: repo,
        userId: 'u1',
        machine: Machine.fromId('leg-press'),
      );
      await vm.load();

      expect(await vm.save('abc'), isNull);
      expect(vm.inputError, isNotNull);
      expect(vm.history, isEmpty);
    });
  });
}
