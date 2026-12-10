import 'package:drift/native.dart';
import 'package:fitpulse_qr/data/local/app_database.dart';
import 'package:fitpulse_qr/features/machines/model/machine.dart';
import 'package:fitpulse_qr/features/machines/repository/pr_repository.dart';
import 'package:fitpulse_qr/features/machines/viewmodel/machine_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('set ve tekrar doğrulaması', () {
    test('geçerli değerler', () {
      expect(MachineDetailViewModel.parseSets('3').value, 3);
      expect(MachineDetailViewModel.parseReps(' 12 ').value, 12);
    });

    test('boş, ondalık ve aralık dışı değerler reddedilir', () {
      expect(MachineDetailViewModel.parseSets('').error, 'Set gir.');
      expect(MachineDetailViewModel.parseReps('').error, 'Tekrar gir.');
      expect(MachineDetailViewModel.parseReps('8,5').error, 'Tam sayı gir.');
      expect(MachineDetailViewModel.parseSets('0').error, '1 ile 10 arası.');
      expect(MachineDetailViewModel.parseReps('31').error, '1 ile 30 arası.');
    });
  });

  group('kaydetme', () {
    late AppDatabase db;
    late MachineDetailViewModel vm;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      vm = MachineDetailViewModel(
        repository: PrRepository(db),
        userId: 'u1',
        machine: Machine.fromId('leg-press'),
      );
      await vm.load();
    });

    tearDown(() async {
      vm.dispose();
      await db.close();
    });

    test('geçersiz girdide kaydetmez, her alanın hatasını gösterir', () async {
      final message = await vm.save(weight: '', sets: 'x', reps: '40');

      expect(message, isNull);
      expect(vm.weightError, isNotNull);
      expect(vm.setsError, isNotNull);
      expect(vm.repsError, isNotNull);
      expect(vm.history, isEmpty);
    });

    test('ilk kayıt "Kaydedildi", 1RM\'i aşan kayıt "Yeni rekor!"', () async {
      expect(await vm.save(weight: '80', sets: '3', reps: '6'), 'Kaydedildi.');
      expect(vm.best!.oneRepMax, 96);

      // Daha hafif ama daha çok tekrar: 1RM 85 × (1 + 8/30) = 107,5
      expect(await vm.save(weight: '85', sets: '3', reps: '8'), 'Yeni rekor!');
      expect(vm.best!.weightKg, 85);
    });

    test('kilo artsa da 1RM düşükse rekor değildir', () async {
      await vm.save(weight: '80', sets: '3', reps: '10'); // 1RM 106,5
      final message = await vm.save(weight: '90', sets: '1', reps: '1');

      expect(message, 'Kaydedildi.');
      expect(vm.best!.weightKg, 80);
    });
  });
}
