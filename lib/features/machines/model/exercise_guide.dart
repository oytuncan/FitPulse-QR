/// Bir makinenin doğru kullanım rehberi.
class ExerciseGuide {
  const ExerciseGuide({
    required this.targetMuscles,
    required this.steps,
    required this.commonMistakes,
    this.safetyNote,
  });

  /// Çalışan kas grupları (örn. "Göğüs", "Arka kol").
  final List<String> targetMuscles;

  /// Hareketin adım adım doğru yapılışı.
  final List<String> steps;

  /// Sık yapılan form hataları.
  final List<String> commonMistakes;

  /// Varsa ek güvenlik uyarısı.
  final String? safetyNote;
}
