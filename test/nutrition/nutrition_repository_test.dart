import 'package:drift/native.dart';
import 'package:fitpulse_qr/data/local/app_database.dart';
import 'package:fitpulse_qr/features/nutrition/model/nutrition_calculator.dart';
import 'package:fitpulse_qr/features/nutrition/model/nutrition_profile.dart';
import 'package:fitpulse_qr/features/nutrition/repository/nutrition_repository.dart';
import 'package:flutter_test/flutter_test.dart';

NutritionProfile profile({double weightKg = 80, Goal goal = Goal.maintain}) {
  final input = NutritionInput(
    gender: Gender.female,
    age: 30,
    heightCm: 165,
    weightKg: weightKg,
    activityLevel: ActivityLevel.light,
    goal: goal,
  );
  return NutritionProfile(
    input: input,
    result: NutritionCalculator.calculate(input),
    // Saniye hassasiyeti: drift tarihleri saniye olarak saklar.
    updatedAt: DateTime(2026, 11, 20, 14, 5),
  );
}

void main() {
  late AppDatabase db;
  late NutritionRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = NutritionRepository(db);
  });

  tearDown(() => db.close());

  test('profil yoksa null döner', () async {
    expect(await repo.getProfile('u1'), isNull);
  });

  test('kaydedilen profil aynen geri okunur', () async {
    final saved = profile(goal: Goal.lose);
    await repo.saveProfile('u1', saved);

    final loaded = (await repo.getProfile('u1'))!;
    expect(loaded.input.gender, Gender.female);
    expect(loaded.input.age, 30);
    expect(loaded.input.heightCm, 165);
    expect(loaded.input.weightKg, 80);
    expect(loaded.input.activityLevel, ActivityLevel.light);
    expect(loaded.input.goal, Goal.lose);
    expect(loaded.result.calories, saved.result.calories);
    expect(loaded.result.proteinG, saved.result.proteinG);
    expect(loaded.result.carbsG, saved.result.carbsG);
    expect(loaded.result.fatG, saved.result.fatG);
    expect(loaded.updatedAt, saved.updatedAt);
  });

  test('ikinci kayıt aynı kullanıcının profilinin üzerine yazar', () async {
    await repo.saveProfile('u1', profile(weightKg: 80));
    await repo.saveProfile('u1', profile(weightKg: 75));

    expect((await repo.getProfile('u1'))!.input.weightKg, 75);
    expect(await db.select(db.nutritionProfiles).get(), hasLength(1));
  });

  test('farklı kullanıcıların profilleri ayrı tutulur', () async {
    await repo.saveProfile('u1', profile(weightKg: 80));
    await repo.saveProfile('u2', profile(weightKg: 60));

    expect((await repo.getProfile('u1'))!.input.weightKg, 80);
    expect((await repo.getProfile('u2'))!.input.weightKg, 60);
  });
}
