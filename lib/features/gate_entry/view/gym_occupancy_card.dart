import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../model/gym_occupancy.dart';
import '../viewmodel/gym_occupancy_viewmodel.dart';

/// Ana Sayfa'daki canlı "Salon Doluluğu" kartı. Doluluğa göre yeşil (sakin),
/// sarı (orta yoğun) ya da kırmızı (yoğun) renge bürünür.
class GymOccupancyCard extends StatelessWidget {
  const GymOccupancyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GymOccupancyViewModel>();
    final occupancy = vm.occupancy;

    if (vm.isLoading) {
      return const _CardShell(
        color: null,
        child: SizedBox(
          height: _ring,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Hiç veri gelmediyse hata göster; daha önce veri geldiyse son bilinen
    // değeri hata açıklamasıyla birlikte göster.
    if (occupancy == null) {
      return _CardShell(
        color: null,
        child: _Unavailable(message: vm.errorMessage),
      );
    }

    final color = _levelColor(occupancy.level);
    return _CardShell(
      color: color,
      child: _OccupancyContent(
        occupancy: occupancy,
        color: color,
        errorMessage: vm.errorMessage,
      ),
    );
  }
}

/// Halka göstergenin çapı.
const double _ring = 132;

Color _levelColor(OccupancyLevel level) => switch (level) {
  OccupancyLevel.quiet => AppColors.occupancyQuiet,
  OccupancyLevel.moderate => AppColors.occupancyModerate,
  OccupancyLevel.busy => AppColors.occupancyBusy,
};

String _levelHint(GymOccupancy occupancy) {
  if (occupancy.isFull) return 'Salon şu an tam kapasite dolu.';
  return switch (occupancy.level) {
    OccupancyLevel.quiet => 'Salon rahat, antrenman için ideal zaman.',
    OccupancyLevel.moderate => 'Biraz kalabalık, bazı makinelerde sıra olabilir.',
    OccupancyLevel.busy => 'Salon kalabalık, daha sakin bir saati deneyebilirsin.',
  };
}

/// Başlık satırı ve seviye rengine göre boyanan çerçeve. [color] null ise
/// nötr (yükleniyor / hata) görünüm.
class _CardShell extends StatelessWidget {
  const _CardShell({required this.color, required this.child});

  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius + 4),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: color == null ? 0.06 : 0.22),
            AppColors.surface,
          ],
        ),
        boxShadow: [
          if (color != null)
            BoxShadow(
              color: accent.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Salon Doluluğu',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (color != null) _LiveBadge(color: accent),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}

class _OccupancyContent extends StatelessWidget {
  const _OccupancyContent({
    required this.occupancy,
    required this.color,
    required this.errorMessage,
  });

  final GymOccupancy occupancy;
  final Color color;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _OccupancyRing(percent: occupancy.percent, color: color),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LevelPill(label: occupancy.level.label, color: color),
                  const SizedBox(height: AppSpacing.md),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${occupancy.activeCount}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: ' / ${occupancy.capacity} kişi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    errorMessage ?? _levelHint(occupancy),
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _LevelScale(current: occupancy.level),
      ],
    );
  }
}

/// Ortasında büyük yüzde yazan, renkli ilerleme halkası.
class _OccupancyRing extends StatelessWidget {
  const _OccupancyRing({required this.percent, required this.color});

  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Değer ve renk değişince yumuşak geçiş yapar.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: percent.clamp(0, 100) / 100),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: color),
          duration: const Duration(milliseconds: 500),
          builder: (context, animatedColor, _) {
            final ringColor = animatedColor ?? color;
            return SizedBox.square(
              dimension: _ring,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: value,
                  color: ringColor,
                  trackColor: Colors.white.withValues(alpha: 0.08),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '%$percent',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: ringColor,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'dolu',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  static const _stroke = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = trackColor);
    if (progress <= 0) return;

    // Hafif parıltı, ardından asıl yay.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke + 6
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

/// "Sakin" / "Orta Yoğun" / "Yoğun" etiketi.
class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 4,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm - 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Üç seviyeyi yan yana gösteren ölçek; mevcut seviye parlak, diğerleri soluk.
class _LevelScale extends StatelessWidget {
  const _LevelScale({required this.current});

  final OccupancyLevel current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        for (final (index, level) in OccupancyLevel.values.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.sm - 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: level == current ? 8 : 6,
                  decoration: BoxDecoration(
                    color: _levelColor(level)
                        .withValues(alpha: level == current ? 1 : 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  level.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: level == current
                        ? _levelColor(level)
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight:
                        level == current ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Verinin canlı geldiğini gösteren, nabız gibi atan nokta.
class _LiveBadge extends StatefulWidget {
  const _LiveBadge({required this.color});

  final Color color;

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: Tween<double>(begin: 0.3, end: 1).animate(_controller),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(
          'CANLI',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: widget.color,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(Icons.cloud_off, size: 40, color: muted),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Doluluk bilgisi alınamadı',
                style: theme.textTheme.titleMedium,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
