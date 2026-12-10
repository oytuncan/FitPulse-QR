import 'package:drift/native.dart';
import 'package:fitpulse_qr/data/local/app_database.dart';
import 'package:fitpulse_qr/features/machines/repository/pr_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late PrRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = PrRepository(db);
  });

  tearDown(() => db.close());

  Future<void> add(
    String machineId,
    double kg, {
    int sets = 3,
    int reps = 1,
    String userId = 'u1',
  }) =>
      repo.addRecord(
        userId: userId,
        machineId: machineId,
        weightKg: kg,
        sets: sets,
        reps: reps,
      );

  group('PrRepository', () {
    test('set ve tekrar kaydedilip geri okunur', () async {
      await add('leg-press', 100, sets: 4, reps: 8);

      final history =
          await repo.getHistory(userId: 'u1', machineId: 'leg-press');
      expect(history, hasLength(1));
      expect(history.single.sets, 4);
      expect(history.single.reps, 8);
    });

    test('geçmiş yeniden eskiye sıralanır', () async {
      await add('bench-press', 60);
      await add('bench-press', 70);
      await add('bench-press', 65);

      final history =
          await repo.getHistory(userId: 'u1', machineId: 'bench-press');
      expect(history.map((e) => e.weightKg), [65, 70, 60]);
    });

    test('rekor listesi makine başına 1RM\'i en yüksek kaydı seçer', () async {
      await add('leg-press', 120, reps: 1); // 1RM 120
      await add('leg-press', 100, reps: 10); // 1RM 133,5
      await add('bench-press', 60, reps: 1);

      final records = await repo.getPersonalRecords(userId: 'u1');
      expect(records.map((r) => r.machine.id), ['leg-press', 'bench-press']);
      expect(records.first.best.weightKg, 100);
      expect(records.first.best.oneRepMax, 133.5);
    });

    test('kullanıcıların kayıtları birbirine karışmaz', () async {
      await add('leg-press', 100, userId: 'u1');
      await add('leg-press', 200, userId: 'u2');

      final records = await repo.getPersonalRecords(userId: 'u1');
      expect(records.single.best.weightKg, 100);
    });
  });

  group('şema geçişi v2 -> v3', () {
    test('eski kayıtlar korunur ve 1 set × 1 tekrar sayılır', () async {
      await db.close();
      // v2'deki tablo: sets ve reps sütunları yok.
      db = AppDatabase.forTesting(NativeDatabase.memory(setup: (raw) {
        raw.execute('''
          CREATE TABLE pr_records (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            machine_id TEXT NOT NULL,
            weight_kg REAL NOT NULL,
            created_at INTEGER NOT NULL
          );
        ''');
        raw.execute(
          "INSERT INTO pr_records (user_id, machine_id, weight_kg, created_at) "
          "VALUES ('u1', 'leg-press', 100, 1764000000);",
        );
        raw.execute('PRAGMA user_version = 2;');
      }));
      repo = PrRepository(db);

      final history =
          await repo.getHistory(userId: 'u1', machineId: 'leg-press');
      expect(history.single.weightKg, 100);
      expect(history.single.sets, 1);
      expect(history.single.reps, 1);
      expect(history.single.oneRepMax, 100);
    });
  });
}
