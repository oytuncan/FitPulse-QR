import 'machine_catalog.dart';

/// Makinenin çalıştırdığı ana kas grubu.
enum MuscleGroup {
  chest('Göğüs'),
  back('Sırt'),
  legs('Bacak'),
  shoulders('Omuz'),
  arms('Kol');

  const MuscleGroup(this.label);

  /// Ekranda gösterilen Türkçe ad.
  final String label;
}

/// Salondaki bir makine ve doğru kullanım rehberi.
class Machine {
  const Machine({
    required this.id,
    required this.name,
    this.muscleGroup,
    this.steps = const [],
    this.tips = const [],
  });

  final String id;
  final String name;

  /// Katalogda olmayan makinelerde (eski kayıtlar) null.
  final MuscleGroup? muscleGroup;

  /// Doğru kullanım adımları (sırayla).
  final List<String> steps;

  /// Kısa ipuçları ve uyarılar.
  final List<String> tips;

  /// Rehber GIF'inin yolu. Dosya henüz eklenmemiş olabilir; ekran bunu
  /// yer tutucuyla karşılar.
  String get gifAsset => 'assets/gifs/$id.gif';

  /// Makine yerel katalogda tanımlı mı (rehberi var mı)?
  bool get isCataloged => muscleGroup != null;

  static const _qrPrefix = 'fitpulse:machine:';
  static final _validId = RegExp(r'^[a-zA-Z0-9_-]+$');

  /// QR içeriği `fitpulse:machine:<id>` formatındaysa makineyi döndürür,
  /// değilse null. Format doğru ama id katalogda yoksa dönen makinenin
  /// [isCataloged] değeri false olur.
  static Machine? fromQr(String raw) {
    final text = raw.trim();
    if (!text.startsWith(_qrPrefix)) return null;

    final id = text.substring(_qrPrefix.length);
    if (!_validId.hasMatch(id)) return null;

    return Machine.fromId(id);
  }

  /// Id'ye göre katalogdaki makineyi döndürür. Katalogda yoksa (ör. eski bir
  /// rekor kaydı) adı id'den üretilen, rehbersiz bir makine oluşturur.
  factory Machine.fromId(String id) =>
      findCatalogMachine(id) ?? Machine(id: id, name: _nameFromId(id));

  /// "bench-press" -> "Bench Press"
  static String _nameFromId(String id) {
    return id
        .split(RegExp(r'[-_]'))
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
