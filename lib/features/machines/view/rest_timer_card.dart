import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../viewmodel/rest_timer_viewmodel.dart';

/// Makine detayındaki dinlenme sayacı kartı. ViewModel ekran seviyesinde
/// sağlanır; kart listede kaydırılıp yeniden oluşsa da sayaç devam eder.
class RestTimerCard extends StatelessWidget {
  const RestTimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RestTimerViewModel>();
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text('Dinlenme', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<int>(
              segments: [
                for (final s in RestTimerViewModel.presets)
                  ButtonSegment(value: s, label: Text('$s sn')),
              ],
              selected: {vm.selectedSeconds},
              showSelectedIcon: false,
              // Sayaç çalışırken süre değiştirilemez.
              onSelectionChanged:
                  vm.isRunning ? null : (s) => vm.select(s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              formatCountdown(vm.remaining),
              textAlign: TextAlign.center,
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: vm.isRunning ? vm.progress : 0,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 48,
              child: vm.isRunning
                  ? OutlinedButton.icon(
                      onPressed: vm.cancel,
                      icon: const Icon(Icons.stop),
                      label: const Text('Durdur'),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: vm.start,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Dinlenmeyi Başlat'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
