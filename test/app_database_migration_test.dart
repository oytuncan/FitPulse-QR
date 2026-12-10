import 'package:drift/native.dart';
import 'package:fitpulse_qr/data/local/app_database.dart';
import 'package:fitpulse_qr/features/machines/repository/pr_repository.dart';
import 'package:flutter_test/flutter_test.dart';

// Sürüm 2 şeması (sets/reps yok), drift'in ürettiği haliyle.
const _prRecordsV2 =
    'CREATE TABLE "pr_records" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    '"user_id" TEXT NOT NULL, "machine_id" TEXT NOT NULL, '
    '"weight_kg" REAL NOT NULL, "created_at" INTEGER NOT NULL '
    "DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)))";

const _nutritionProfiles =
    'CREATE TABLE "nutrition_profiles" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    '"user_id" TEXT NOT NULL UNIQUE, "gender" TEXT NOT NULL, "age" INTEGER NOT NULL, '
    '"height_cm" REAL NOT NULL, "weight_kg" REAL NOT NULL, '
    '"activity_level" TEXT NOT NULL, "goal" TEXT NOT NULL, '
    '"calories" INTEGER NOT NULL, "protein_g" INTEGER NOT NULL, '
    '"carbs_g" INTEGER NOT NULL, "fat_g" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL)';

/// Verilen şemayla ve sürüm numarasıyla açılan bellek içi veritabanı.
AppDatabase _openWith({required bool hasSetsAndReps}) {
  return AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (raw) {
        raw.execute(_prRecordsV2);
        raw.execute(_nutritionProfiles);
        if (hasSetsAndReps) {
          raw.execute(
            'ALTER TABLE pr_records ADD COLUMN "sets" INTEGER NOT NULL DEFAULT 1',
          );
          raw.execute(
            'ALTER TABLE pr_records ADD COLUMN "reps" INTEGER NOT NULL DEFAULT 1',
          );
        }
        raw.execute(
          "INSERT INTO pr_records (user_id, machine_id, weight_kg) "
          "VALUES ('u1', 'leg-press', 80)",
        );
        raw.userVersion = 2;
      },
    ),
  );
}

void main() {
  group('Sürüm 3 geçişi', () {
    test('sürüm 2 veritabanına sets ve reps eklenir, eski kayıt 1x1 olur',
        () async {
      final db = _openWith(hasSetsAndReps: false);
      addTearDown(db.close);

      final history = await PrRepository(db)
          .getHistory(userId: 'u1', machineId: 'leg-press');
      expect(history.single.sets, 1);
      expect(history.single.reps, 1);
    });

    // Sürüm 3 kurulduktan sonra sürüm 2'li bir derleme kurulursa sütunlar
    // kalır ama sürüm numarası 2'ye düşer. Tekrar sürüm 3'e geçerken
    // sütunlar ikinci kez eklenmeye çalışılmamalı.
    test('sütunlar zaten varsa geçiş hata vermez', () async {
      final db = _openWith(hasSetsAndReps: true);
      addTearDown(db.close);

      final repo = PrRepository(db);
      await repo.addRecord(
        userId: 'u1',
        machineId: 'leg-press',
        weightKg: 90,
        sets: 4,
        reps: 8,
      );
      final history =
          await repo.getHistory(userId: 'u1', machineId: 'leg-press');
      expect(history, hasLength(2));
    });
  });
}
