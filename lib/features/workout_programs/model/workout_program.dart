import '../../machines/model/machine.dart';
import '../../machines/model/machine_catalog.dart';

/// Antrenman programının zorluk seviyesi.
enum ProgramLevel {
  beginner('Başlangıç'),
  intermediate('Orta'),
  advanced('Zor');

  const ProgramLevel(this.label);

  /// Ekranda gösterilen Türkçe ad.
  final String label;
}

/// Bir antrenman gününde yapılacak tek hareket.
///
/// Hareket ya katalogdaki bir makinedir ([ProgramExercise.machine]; rehber ve
/// rekor ekranına bağlanır) ya da katalogda olmayan serbest ağırlık / vücut
/// ağırlığı hareketidir ([ProgramExercise.free]; yalnızca adı gösterilir).
class ProgramExercise {
  const ProgramExercise.machine(
    String this.machineId, {
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.note,
  }) : _freeName = null;

  const ProgramExercise.free(
    String name, {
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.note,
  })  : machineId = null,
        _freeName = name;

  /// Katalogdaki makinenin id'si; serbest harekette null.
  final String? machineId;
  final String? _freeName;

  /// Çalışma seti sayısı (ısınma setleri hariç).
  final int sets;

  /// Set başına hedef: "10-12" (tekrar) ya da "30-45 sn" (süreli hareket).
  final String reps;

  /// Setler arası dinlenme süresi.
  final int restSeconds;

  /// Kısa açıklama (ör. "Her bacak için").
  final String? note;

  /// Katalogdaki makine; serbest harekette ya da id bulunamazsa null.
  Machine? get machine {
    final id = machineId;
    return id == null ? null : findCatalogMachine(id);
  }

  String get name => machine?.name ?? _freeName ?? machineId!;

  /// "3 × 10-12"
  String get prescription => '$sets × $reps';
}

/// Programın bir antrenman günü (ör. "Gün A · Tüm Vücut").
class ProgramDay {
  const ProgramDay({required this.title, required this.exercises});

  final String title;
  final List<ProgramExercise> exercises;
}

/// Bir seviyeye ait haftalık antrenman programı.
class WorkoutProgram {
  const WorkoutProgram({
    required this.level,
    required this.name,
    required this.daysPerWeek,
    required this.sessionMinutes,
    required this.description,
    required this.schedule,
    required this.days,
    required this.guidelines,
  });

  final ProgramLevel level;
  final String name;

  /// Önerilen haftalık antrenman günü sayısı; esnek kısımları [schedule]
  /// açıklar.
  final int daysPerWeek;

  /// Bir antrenmanın yaklaşık süresi (dakika).
  final int sessionMinutes;

  final String description;

  /// Günlerin haftaya nasıl dağıtılacağı.
  final String schedule;

  final List<ProgramDay> days;

  /// İlerleme ve dinlenme kuralları.
  final List<String> guidelines;
}
