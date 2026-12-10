import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../rewards/viewmodel/user_stats_viewmodel.dart';
import '../model/gym_rating.dart';
import '../viewmodel/gym_rating_viewmodel.dart';

/// Ana Sayfa'daki "Salon Değerlendirmesi" kartı: salonun ortalama puanı ve
/// kullanıcının kendi verdiği yıldızlar (dokunarak değiştirilir).
class GymRatingCard extends StatelessWidget {
  const GymRatingCard({super.key});

  static const _notVisitedHint =
      'Puan vermek için önce salon girişindeki turnike QR\'ını okut.';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GymRatingViewModel>();
    final stats = context.watch<UserStatsViewModel>();
    // Kurallar da aynı alana bakar: en az bir turnike girişi.
    final hasVisited = stats.stats?.lastVisitDate != null;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 28,
                  color: AppColors.ratingStar,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Salon Değerlendirmesi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _Summary(vm: vm),
            const Divider(height: AppSpacing.lg),
            _MyRating(
              myStars: vm.myStars,
              enabled: hasVisited && !vm.isLoading,
              onRate: (stars) => _rate(context, vm, stars),
            ),
            if (!stats.isLoading && !hasVisited)
              Text(
                _notVisitedHint,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _rate(
    BuildContext context,
    GymRatingViewModel vm,
    int stars,
  ) async {
    if (stars == vm.myStars) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await vm.rate(stars);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'Değerlendirmen kaydedildi.')),
      );
  }
}

/// Ortalama, yıldızlar ve değerlendirme sayısı.
class _Summary extends StatelessWidget {
  const _Summary({required this.vm});

  final GymRatingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    if (vm.isLoading) {
      return const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    }
    if (vm.errorMessage case final error?) {
      return Text(
        error,
        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
      );
    }

    final summary = vm.summary;
    final average = summary.average;
    if (average == null) {
      return Text(
        'Henüz değerlendirme yok. İlk puanı sen ver!',
        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
      );
    }

    return Semantics(
      label:
          'Ortalama ${summary.averageText} / 5, '
          '${summary.count} değerlendirme',
      excludeSemantics: true,
      child: Row(
        children: [
          Text(
            summary.averageText!,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          for (var i = minStars; i <= maxStars; i++)
            Icon(
              switch (starFillAt(average, i)) {
                StarFill.full => Icons.star_rounded,
                StarFill.half => Icons.star_half_rounded,
                StarFill.empty => Icons.star_border_rounded,
              },
              size: 22,
              color: AppColors.ratingStar,
            ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${summary.count} değerlendirme',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kullanıcının kendi puanı: 5 dokunulabilir yıldız.
class _MyRating extends StatelessWidget {
  const _MyRating({
    required this.myStars,
    required this.enabled,
    required this.onRate,
  });

  final int? myStars;
  final bool enabled;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mine = myStars;

    return Row(
      children: [
        Expanded(
          child: Text(
            mine == null ? 'Salonu puanla' : 'Senin puanın',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        for (var i = minStars; i <= maxStars; i++)
          IconButton(
            tooltip: '$i yıldız',
            visualDensity: VisualDensity.compact,
            color: AppColors.ratingStar,
            onPressed: enabled ? () => onRate(i) : null,
            icon: Icon(
              mine != null && i <= mine
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
            ),
          ),
      ],
    );
  }
}
