import 'exercise_guide.dart';

/// Katalogdaki bir makinenin görünen adı ve kullanım rehberi.
class MachineCatalogEntry {
  const MachineCatalogEntry({required this.name, required this.guide});

  final String name;
  final ExerciseGuide guide;
}

/// Salondaki makinelerin sabit listesi. Uygulamanın içinde gelir, internet
/// gerekmez. QR kodundaki id (`fitpulse:machine:<id>`) bu listedeki anahtardır.
///
/// Yeni makine eklemek için [entries] içine bir kayıt eklemek yeterli; id
/// küçük harf ve tire ile yazılmalı (örn. `leg-press`).
class MachineCatalog {
  MachineCatalog._();

  /// id'ye göre makine; katalogda yoksa null. Büyük/küçük harf fark etmez.
  static MachineCatalogEntry? find(String id) => entries[id.toLowerCase()];

  static const Map<String, MachineCatalogEntry> entries = {
    'bench-press': MachineCatalogEntry(
      name: 'Bench Press',
      guide: ExerciseGuide(
        targetMuscles: ['Göğüs', 'Ön omuz', 'Arka kol'],
        steps: [
          'Sehpaya sırtüstü uzan; gözlerin barın hizasında olsun.',
          'Ayaklarını yere sağlam bas, kürek kemiklerini geriye ve aşağıya '
              'sıkıştır.',
          'Barı omuz genişliğinden biraz geniş tut, bilekleri düz tut.',
          'Barı kontrollü şekilde göğsünün alt kısmına indir.',
          'Nefes vererek barı başlangıç noktasına it.',
        ],
        commonMistakes: [
          'Barı göğüsten sektirmek.',
          'Kalçayı sehpadan kaldırmak.',
          'Dirsekleri vücuda 90 derece açmak (omuzlara yük bindirir).',
        ],
        safetyNote: 'Ağır setlerde mutlaka yardımcı (spotter) ile çalış.',
      ),
    ),
    'leg-press': MachineCatalogEntry(
      name: 'Leg Press',
      guide: ExerciseGuide(
        targetMuscles: ['Ön bacak', 'Kalça', 'Arka bacak'],
        steps: [
          'Sırtını ve kalçanı mindere tam yasla.',
          'Ayaklarını platforma omuz genişliğinde yerleştir.',
          'Güvenlik kollarını aç ve platformu kontrollü şekilde indir.',
          'Dizler yaklaşık 90 dereceye gelince dur.',
          'Topuklarından iterek platformu yukarı kaldır.',
        ],
        commonMistakes: [
          'Dizleri en üstte tamamen kilitlemek.',
          'Kalçanın minderden kalkmasına izin verecek kadar derine inmek.',
          'Dizlerin içe doğru kapanması.',
        ],
        safetyNote: 'Set bitince güvenlik kollarını kapatmadan platformu '
            'bırakma.',
      ),
    ),
    'lat-pulldown': MachineCatalogEntry(
      name: 'Lat Pulldown',
      guide: ExerciseGuide(
        targetMuscles: ['Sırt (kanat)', 'Ön kol', 'Arka omuz'],
        steps: [
          'Diz pedini bacaklarını sabitleyecek şekilde ayarla.',
          'Barı omuz genişliğinden geniş, avuçlar öne bakacak şekilde tut.',
          'Göğsünü hafif öne çıkar, gövdeni biraz geriye yasla.',
          'Dirsekleri aşağı ve geriye çekerek barı üst göğsüne indir.',
          'Barı kontrollü şekilde yukarı bırak, kolları tam aç.',
        ],
        commonMistakes: [
          'Barı ensenin arkasına çekmek.',
          'Gövdeyi sallayarak ivme kazanmak.',
          'Hareketi kollarla yapıp sırtı çalıştırmamak.',
        ],
      ),
    ),
    'seated-row': MachineCatalogEntry(
      name: 'Seated Row',
      guide: ExerciseGuide(
        targetMuscles: ['Orta sırt', 'Kanat', 'Ön kol'],
        steps: [
          'Oturup ayaklarını basamaklara yerleştir, dizlerini hafif bük.',
          'Tutacağı kavra, sırtın dik ve göğsün açık olsun.',
          'Dirsekleri gövdene yakın tutarak tutacağı karnına çek.',
          'Kürek kemiklerini birbirine yaklaştırıp bir an bekle.',
          'Kolları kontrollü şekilde tekrar uzat.',
        ],
        commonMistakes: [
          'Belden öne arkaya sallanmak.',
          'Omuzları kulaklara doğru kaldırmak.',
          'Sırtı yuvarlamak.',
        ],
      ),
    ),
    'shoulder-press': MachineCatalogEntry(
      name: 'Shoulder Press',
      guide: ExerciseGuide(
        targetMuscles: ['Omuz', 'Arka kol', 'Üst göğüs'],
        steps: [
          'Koltuğu, tutacaklar omuz hizasında olacak şekilde ayarla.',
          'Sırtını mindere tam yasla, karnını sık.',
          'Tutacakları yukarı doğru it, dirsekleri tamamen kilitleme.',
          'Ağırlığı omuz hizasına kadar kontrollü şekilde indir.',
        ],
        commonMistakes: [
          'Beli minderden kaldırıp aşırı kavis vermek.',
          'Ağırlığı hızla düşürmek.',
          'Boynu öne uzatmak.',
        ],
      ),
    ),
    'leg-extension': MachineCatalogEntry(
      name: 'Leg Extension',
      guide: ExerciseGuide(
        targetMuscles: ['Ön bacak (quadriceps)'],
        steps: [
          'Koltuğu, diz eklemin makinenin dönme noktasıyla aynı hizada '
              'olacak şekilde ayarla.',
          'Ayak pedini ayak bileğinin hemen üstüne yerleştir.',
          'Yan tutacakları kavra, kalçanı koltukta sabit tut.',
          'Bacaklarını uzatarak pedi yukarı kaldır, en üstte kısa bekle.',
          'Kontrollü şekilde başlangıca indir.',
        ],
        commonMistakes: [
          'Ağırlığı savurarak kaldırmak.',
          'Kalçayı koltuktan kaldırmak.',
          'Ağırlığı aşağıda serbest bırakmak.',
        ],
        safetyNote: 'Diz ağrın varsa hafif ağırlıkla ve kısmi hareket '
            'açısıyla çalış.',
      ),
    ),
    'leg-curl': MachineCatalogEntry(
      name: 'Leg Curl',
      guide: ExerciseGuide(
        targetMuscles: ['Arka bacak (hamstring)', 'Baldır'],
        steps: [
          'Diz eklemini makinenin dönme noktasıyla aynı hizaya getir.',
          'Pedi ayak bileğinin hemen üstüne yerleştir.',
          'Topuklarını kalçana doğru çekerek pedi bük.',
          'En üstte kısa bekle, ardından kontrollü şekilde indir.',
        ],
        commonMistakes: [
          'Kalçayı kaldırarak hareketi kolaylaştırmak.',
          'Hareketi yarım açıda yapmak.',
          'İnişte ağırlığı bırakmak.',
        ],
      ),
    ),
    'pec-deck': MachineCatalogEntry(
      name: 'Pec Deck',
      guide: ExerciseGuide(
        targetMuscles: ['Göğüs', 'Ön omuz'],
        steps: [
          'Koltuğu, tutacaklar göğüs hizasında olacak şekilde ayarla.',
          'Sırtını mindere yasla, dirsekleri hafif bükülü tut.',
          'Kolları önde birleştirirken göğsünü sık.',
          'Kontrollü şekilde, omuzlarda gerilme hissedene kadar geri aç.',
        ],
        commonMistakes: [
          'Kolları geriye aşırı açmak (omuz sakatlığı riski).',
          'Dirsekleri tamamen düzleştirmek.',
          'Sırtı minderden ayırmak.',
        ],
      ),
    ),
  };
}
