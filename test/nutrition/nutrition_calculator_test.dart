import 'package:fitpulse_qr/features/nutrition/model/nutrition_calculator.dart';
import 'package:fitpulse_qr/features/nutrition/model/nutrition_profile.dart';
import 'package:fitpulse_qr/features/nutrition/viewmodel/nutrition_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

NutritionInput input({
  Gender gender = Gender.male,
  int age = 25,
  double heightCm = 180,
  double weightKg = 80,
  ActivityLevel activity = ActivityLevel.moderate,
  Goal goal = Goal.maintain,
}) =>
    NutritionInput(
      gender: gender,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      activityLevel: activity,
      goal: goal,
    );

void main() {
  group('NutritionCalculator', () {
    test('Mifflin-St Jeor BMR', () {
      // 10*80 + 6.25*180 - 5*25 = 1800
      expect(NutritionCalculator.bmr(input()), 1805);
      expect(NutritionCalculator.bmr(input(gender: Gender.female)), 1639);
    });

    test('kilomu koru hedefinde kalori TDEE\'ye eşittir', () {
      // 1805 * 1.55 = 2797.75
      final r = NutritionCalculator.calculate(input());
      expect(r.calories, 2798);
      expect(r.proteinG, 144); // 1.8 * 80
      expect(r.fatG, 78); // 2798 * 0.25 / 9
    });

    test('makroların kalorisi toplam kaloriyle uyumludur', () {
      for (final goal in Goal.values) {
        final r = NutritionCalculator.calculate(input(goal: goal));
        final macroKcal = r.proteinG * 4 + r.carbsG * 4 + r.fatG * 9;
        expect((macroKcal - r.calories).abs(), lessThanOrEqualTo(10),
            reason: goal.name);
      }
    });

    test('kilo ver < koru < kilo al', () {
      final lose = NutritionCalculator.calculate(input(goal: Goal.lose));
      final keep = NutritionCalculator.calculate(input(goal: Goal.maintain));
      final gain = NutritionCalculator.calculate(input(goal: Goal.gain));

      expect(lose.calories, lessThan(keep.calories));
      expect(keep.calories, lessThan(gain.calories));
    });

    test('kalori güvenlik alt sınırının altına inmez', () {
      final r = NutritionCalculator.calculate(input(
        gender: Gender.female,
        age: 80,
        heightCm: 140,
        weightKg: 35,
        activity: ActivityLevel.sedentary,
        goal: Goal.lose,
      ));
      expect(r.calories, 1200);
    });

    test('karbonhidrat hiçbir zaman eksiye düşmez', () {
      final r = NutritionCalculator.calculate(input(
        gender: Gender.female,
        age: 90,
        heightCm: 120,
        weightKg: 300,
        activity: ActivityLevel.sedentary,
        goal: Goal.lose,
      ));
      expect(r.carbsG, greaterThanOrEqualTo(0));
    });
  });

  group('NutritionViewModel doğrulama', () {
    test('yaş: tam sayı ve 14-100 arası', () {
      expect(NutritionViewModel.validateAge('25').value, 25);
      for (final bad in ['', '13', '101', '25,5', 'yirmi']) {
        expect(NutritionViewModel.validateAge(bad).error, isNotNull,
            reason: bad);
      }
    });

    test('boy: 120-230 cm, virgül kabul edilir', () {
      expect(NutritionViewModel.validateHeight('175,5').value, 175.5);
      expect(NutritionViewModel.validateHeight('119').error, isNotNull);
      expect(NutritionViewModel.validateHeight('231').error, isNotNull);
    });

    test('kilo: 30-300 kg, nokta kabul edilir', () {
      expect(NutritionViewModel.validateWeight('72.5').value, 72.5);
      expect(NutritionViewModel.validateWeight('29').error, isNotNull);
      expect(NutritionViewModel.validateWeight('-70').error, isNotNull);
    });
  });
}
