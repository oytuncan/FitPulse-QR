import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../machines/model/machine.dart';
import '../../machines/view/machine_detail_screen.dart';
import '../model/program_catalog.dart';
import '../model/workout_program.dart';

/// Başlangıç, Orta ve Zor seviye antrenman programları; her seviye bir sekme.
/// Veriler sabit olduğundan ViewModel'e gerek yok.
class WorkoutProgramsScreen extends StatelessWidget {
  const WorkoutProgramsScreen({super.key});

  /// Ana Sayfa ve Profil'den bu ekranı açmak için.
  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WorkoutProgramsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: workoutPrograms.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Antrenman Programları'),
          bottom: TabBar(
            tabs: [
              for (final program in workoutPrograms)
                Tab(text: program.level.label),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final program in workoutPrograms)
              _ProgramView(program: program),
          ],
        ),
      ),
    );
  }
}

class _ProgramView extends StatelessWidget {
  const _ProgramView({required this.program});

  final WorkoutProgram program;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _SummaryCard(program: program),
        const SizedBox(height: AppSpacing.lg),
        Text('Antrenman Günleri', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Makine hareketlerine dokunarak rehberini açabilir, setlerini '
          'kaydedebilirsin.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final day in program.days) ...[
          _DayCard(day: day),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.md),
        Text('Kurallar', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final rule in [...program.guidelines, ...generalGuidelines])
          _Guideline(text: rule),
      ],
    );
  }
}

/// Program adı, haftalık gün / süre etiketleri, açıklama ve haftalık düzen.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.program});

  final WorkoutProgram program;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              program.name,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                Chip(
                  avatar: const Icon(Icons.calendar_today, size: 18),
                  label: Text('Haftada ${program.daysPerWeek} gün'),
                ),
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text('~${program.sessionMinutes} dk'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(program.description),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.event_repeat,
                    size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(program.schedule, style: muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Açılır kapanır antrenman günü kartı.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final ProgramDay day;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // Kartın yuvarlak köşeleri korunsun; ExpansionTile çizgi çizmesin.
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(day.title),
        subtitle: Text('${day.exercises.length} hareket'),
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        children: [
          for (final exercise in day.exercises)
            _ExerciseTile(exercise: exercise),
        ],
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise});

  final ProgramExercise exercise;

  void _openMachine(BuildContext context, Machine machine) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MachineDetailScreen(machine: machine)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final machine = exercise.machine;
    final note = exercise.note;

    return ListTile(
      leading: Icon(
        machine != null ? Icons.precision_manufacturing : Icons.fitness_center,
      ),
      title: Text(exercise.name),
      subtitle: Text(
        '${exercise.prescription} · '
        '${formatRest(exercise.restSeconds)} dinlenme'
        '${note != null ? '\n$note' : ''}',
      ),
      isThreeLine: note != null,
      trailing: machine != null ? const Icon(Icons.chevron_right) : null,
      onTap: machine != null ? () => _openMachine(context, machine) : null,
    );
  }
}

class _Guideline extends StatelessWidget {
  const _Guideline({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
