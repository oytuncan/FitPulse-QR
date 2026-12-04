import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../model/machine.dart';

/// Makine detay ekranındaki doğru kullanım rehberi: kas grubu etiketi,
/// GIF, numaralı adımlar ve ipuçları.
class MachineGuideSection extends StatelessWidget {
  const MachineGuideSection({super.key, required this.machine});

  final Machine machine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muscleGroup = machine.muscleGroup;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (muscleGroup != null)
          Chip(
            avatar: const Icon(Icons.accessibility_new, size: 18),
            label: Text(muscleGroup.label),
          ),
        const SizedBox(height: AppSpacing.md),
        _GuideGif(machine: machine),
        const SizedBox(height: AppSpacing.lg),

        Text('Doğru Kullanım', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final (index, step) in machine.steps.indexed)
          _NumberedStep(number: index + 1, text: step),

        if (machine.tips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('İpuçları', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final tip in machine.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Yuvarlak köşeli kart içinde rehber GIF'i. Dosya yoksa yer tutucu gösterir.
class _GuideGif extends StatelessWidget {
  const _GuideGif({required this.machine});

  final Machine machine;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      // Genişlik kartı doldurur, yükseklik GIF'in kendi oranından gelir.
      child: Image.asset(
        machine.gifAsset,
        width: double.infinity,
        fit: BoxFit.fitWidth,
        // GIF henüz eklenmediyse uygulama çökmez, yer tutucu çizilir.
        errorBuilder: (context, error, stackTrace) => const _GifPlaceholder(),
      ),
    );
  }
}

class _GifPlaceholder extends StatelessWidget {
  const _GifPlaceholder();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 48, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text('Rehber görseli yakında', style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

class _NumberedStep extends StatelessWidget {
  const _NumberedStep({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: scheme.primary,
            child: Text(
              '$number',
              style: TextStyle(fontSize: 12, color: scheme.onPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
