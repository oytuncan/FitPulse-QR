import 'package:fitpulse_qr/features/rewards/model/points_rules.dart';
import 'package:fitpulse_qr/features/rewards/model/user_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isoWeekKey', () {
    test('yıl sınırındaki haftalar', () {
      expect(isoWeekKey(DateTime(2026, 11, 21)), '2026-W47');
      // 1 Ocak 2027 cuma: önceki yılın son haftası.
      expect(isoWeekKey(DateTime(2027, 1, 1)), '2026-W53');
      // 29 Aralık 2025 pazartesi: 2026'nın ilk haftası.
      expect(isoWeekKey(DateTime(2025, 12, 29)), '2026-W01');
    });
  });

  group('visitRewardFor', () {
    final now = DateTime(2026, 11, 21);

    test('günün ilk girişi puan kazandırır', () {
      final r = visitRewardFor(const UserStats(), now)!;
      expect(r.points, dailyVisitPoints);
      expect(r.weekDays, 1);
      expect(r.goalReached, isFalse);
    });

    test('aynı gün ikinci giriş puansız', () {
      final stats = UserStats(lastVisitDate: dateKey(now));
      expect(visitRewardFor(stats, now), isNull);
    });

    test('hedef gününde bonus verilir', () {
      final stats = UserStats(
        weeklyGoalDays: 3,
        weekKey: isoWeekKey(now),
        weekDays: 2,
        lastVisitDate: '2026-11-20',
      );
      final r = visitRewardFor(stats, now)!;
      expect(r.goalReached, isTrue);
      expect(r.points, dailyVisitPoints + weeklyGoalBonus);
    });

    test('yeni haftada sayaç sıfırlanır', () {
      const stats = UserStats(weekKey: '2026-W46', weekDays: 5);
      expect(visitRewardFor(stats, now)!.weekDays, 1);
    });
  });
}
