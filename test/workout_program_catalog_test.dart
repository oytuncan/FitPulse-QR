import 'package:fitpulse_qr/core/utils/formatters.dart';
import 'package:fitpulse_qr/features/machines/model/machine_catalog.dart';
import 'package:fitpulse_qr/features/workout_programs/model/program_catalog.dart';
import 'package:fitpulse_qr/features/workout_programs/model/workout_program.dart';
import 'package:flutter_test/flutter_test.dart';

WorkoutProgram _program(ProgramLevel level) =>
    workoutPrograms.singleWhere((p) => p.level == level);

void main() {
  group('Antrenman programları', () {
    test('her seviyede sırayla tam bir program var', () {
      expect(
        workoutPrograms.map((p) => p.level).toList(),
        ProgramLevel.values,
      );
    });

    test('haftalık gün sayısı ve gün düzeni seviyeye uygun', () {
      final beginner = _program(ProgramLevel.beginner);
      final intermediate = _program(ProgramLevel.intermediate);
      final advanced = _program(ProgramLevel.advanced);

      expect(beginner.daysPerWeek, 3);
      expect(beginner.days, hasLength(2), reason: 'A/B dönüşümlü');
      expect(intermediate.daysPerWeek, 4);
      expect(intermediate.days, hasLength(4));
      expect(advanced.daysPerWeek, 6);
      expect(advanced.days, hasLength(6));
    });

    test('makine hareketleri katalogdaki makinelere bağlı', () {
      for (final program in workoutPrograms) {
        for (final day in program.days) {
          for (final e in day.exercises) {
            final id = e.machineId;
            if (id == null) continue;
            expect(findCatalogMachine(id), isNotNull,
                reason: '${day.title}: $id katalogda yok');
          }
        }
      }
    });

    test('set, tekrar ve dinlenme değerleri seviyeye uygun', () {
      const setRange = {
        ProgramLevel.beginner: (2, 3),
        ProgramLevel.intermediate: (3, 4),
        ProgramLevel.advanced: (4, 4),
      };
      final repsPattern = RegExp(r'^\d+(-\d+)?( sn)?$');

      for (final program in workoutPrograms) {
        final (minSets, maxSets) = setRange[program.level]!;
        for (final day in program.days) {
          expect(day.exercises.length, inInclusiveRange(5, 7),
              reason: day.title);
          for (final e in day.exercises) {
            final where = '${day.title}: ${e.name}';
            expect(e.sets, inInclusiveRange(minSets, maxSets), reason: where);
            expect(e.reps, matches(repsPattern), reason: where);
            expect(e.restSeconds, inInclusiveRange(30, 180), reason: where);
          }
        }
      }
    });

    test('günler bir program içinde tekrar etmiyor', () {
      for (final program in workoutPrograms) {
        final titles = program.days.map((d) => d.title).toSet();
        expect(titles.length, program.days.length, reason: program.name);
      }
    });
  });

  group('ProgramExercise', () {
    test('makine hareketi adını katalogdan alır', () {
      const e = ProgramExercise.machine('leg-press',
          sets: 3, reps: '10-12', restSeconds: 90);
      expect(e.name, 'Leg Press');
      expect(e.machine?.id, 'leg-press');
      expect(e.prescription, '3 × 10-12');
    });

    test('serbest hareketin makinesi yok', () {
      const e = ProgramExercise.free('Plank',
          sets: 2, reps: '20-30 sn', restSeconds: 45);
      expect(e.name, 'Plank');
      expect(e.machine, isNull);
      expect(e.prescription, '2 × 20-30 sn');
    });
  });

  test('formatRest', () {
    expect(formatRest(45), '45 sn');
    expect(formatRest(90), '90 sn');
    expect(formatRest(120), '2 dk');
    expect(formatRest(150), '2,5 dk');
    expect(formatRest(180), '3 dk');
  });
}
