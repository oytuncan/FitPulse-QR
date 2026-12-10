import 'package:drift/drift.dart';

import '../../../data/local/app_database.dart';
import '../model/machine.dart';
import '../model/machine_pr.dart';
import '../model/pr_entry.dart';

/// Kişisel rekor kayıtları. Veritabanına yalnızca bu sınıf üzerinden erişilir.
class PrRepository {
  PrRepository(this._db);

  final AppDatabase _db;

  Future<void> addRecord({
    required String userId,
    required String machineId,
    required double weightKg,
    required int sets,
    required int reps,
  }) {
    return _db.into(_db.prRecords).insert(
          PrRecordsCompanion.insert(
            userId: userId,
            machineId: machineId,
            weightKg: weightKg,
            sets: Value(sets),
            reps: Value(reps),
          ),
        );
  }

  /// Bir makinenin kayıt geçmişi, yeniden eskiye.
  Future<List<PrEntry>> getHistory({
    required String userId,
    required String machineId,
  }) async {
    final rows = await (_db.select(_db.prRecords)
          ..where((r) => r.userId.equals(userId) & r.machineId.equals(machineId))
          ..orderBy([
            (r) => OrderingTerm.desc(r.createdAt),
            (r) => OrderingTerm.desc(r.id),
          ]))
        .get();

    return rows.map(_toEntry).toList();
  }

  /// Kullanıcının her makinedeki rekoru (makine başına tek satır),
  /// tahmini 1RM'e göre azalan sırada.
  Future<List<MachinePr>> getPersonalRecords({required String userId}) async {
    // 1RM SQL'de değil Dart'ta hesaplanır; kullanıcı başına kayıt sayısı az.
    final rows = await (_db.select(_db.prRecords)
          ..where((r) => r.userId.equals(userId)))
        .get();

    final byMachine = <String, List<PrEntry>>{};
    for (final r in rows) {
      byMachine.putIfAbsent(r.machineId, () => []).add(_toEntry(r));
    }

    final records = [
      for (final MapEntry(key: machineId, value: entries) in byMachine.entries)
        MachinePr(
          machine: Machine.fromId(machineId),
          best: PrEntry.best(entries)!,
        ),
    ]..sort((a, b) => b.best.oneRepMax.compareTo(a.best.oneRepMax));
    return records;
  }

  static PrEntry _toEntry(PrRecord r) => PrEntry(
        weightKg: r.weightKg,
        sets: r.sets,
        reps: r.reps,
        createdAt: r.createdAt,
      );
}
