import 'machine.dart';

/// Salondaki makinelerin yerel kataloğu. İnternet gerektirmez; yeni makine
/// eklemek için listeye bir kayıt ve `assets/gifs/<id>.gif` dosyası eklenir.
/// Adımlar form odaklıdır; ağırlık önerisi bilerek verilmez.
const List<Machine> machineCatalog = [
  Machine(
    id: 'bench-press',
    name: 'Bench Press',
    muscleGroup: MuscleGroup.chest,
    steps: [
      'Sehpaya sırtüstü uzan; gözlerin barın hizasında, ayakların yere tam '
          'basacak şekilde olsun.',
      'Barı omuz genişliğinden biraz geniş, avuç içleri ayağa bakacak '
          'şekilde kavra.',
      'Kürek kemiklerini geriye ve aşağı sıkıştır, barı raftan kaldırıp '
          'göğsünün üstüne getir.',
      'Nefes alarak barı kontrollü şekilde göğsünün alt kısmına indir; '
          'dirsekler gövdeyle yaklaşık 45 derece açı yapsın.',
      'Nefes vererek barı ayakların yerden kalkmadan başlangıç noktasına it.',
    ],
    tips: [
      'Ağır setlerde mutlaka bir yardımcı (spotter) iste.',
      'Barı göğsünden sektirme, kalçanı sehpadan kaldırma.',
    ],
  ),
  Machine(
    id: 'lat-pulldown',
    name: 'Lat Pulldown',
    muscleGroup: MuscleGroup.back,
    steps: [
      'Diz pedini, dizlerin pedin altına sıkıca oturacak şekilde ayarla.',
      'Barı omuz genişliğinden geniş kavra ve gövden hafif geride, göğsün '
          'yukarıda olacak şekilde otur.',
      'Kürek kemiklerini aşağı çekerek hareketi başlat, barı göğsünün üst '
          'kısmına doğru çek.',
      'Barı kontrollü şekilde, kolların tamamen uzanana kadar yukarı bırak.',
    ],
    tips: [
      'Barı ensenin arkasına çekme; omuz eklemini zorlar.',
      'Gövdeni sallayarak ivme kazanma, hareketi sırt kaslarınla yap.',
    ],
  ),
  Machine(
    id: 'leg-press',
    name: 'Leg Press',
    muscleGroup: MuscleGroup.legs,
    steps: [
      'Sırtını ve kalçanı mindere tam yasla.',
      'Ayaklarını platforma kalça genişliğinde, parmak uçları hafif dışa '
          'bakacak şekilde koy.',
      'Güvenlik kollarını aç ve platformu dizlerin yaklaşık 90 derece '
          'bükülene kadar kontrollü indir.',
      'Topuklarından iterek platformu, dizlerini tam kilitlemeden yukarı it.',
      'Set bitince güvenlik kollarını kapatıp platformu yerine bırak.',
    ],
    tips: [
      'Dizlerin içe çökmesin; ayak parmaklarınla aynı yöne baksın.',
      'Platformu çok aşağı indirip belini minderden kaldırma.',
    ],
  ),
  Machine(
    id: 'chest-press',
    name: 'Chest Press',
    muscleGroup: MuscleGroup.chest,
    steps: [
      'Koltuğu, tutamaçlar göğsünün orta hizasına gelecek şekilde ayarla.',
      'Sırtını pede yasla, ayaklarını yere sabitle ve tutamaçları kavra.',
      'Nefes vererek tutamaçları dirsekleri tam kilitlemeden ileri it.',
      'Nefes alarak tutamaçları göğüs hizasına kadar kontrollü geri getir.',
    ],
    tips: [
      'Omuzlarını kulaklarına doğru kaldırma, aşağıda ve geride tut.',
      'Ağırlığı dönüşte bırakma; plakalar birbirine çarpmasın.',
    ],
  ),
  Machine(
    id: 'seated-row',
    name: 'Seated Row',
    muscleGroup: MuscleGroup.back,
    steps: [
      'Göğüs pedini ya da koltuğu, kolların uzanmışken tutamaçlara '
          'rahatça ulaşacak şekilde ayarla.',
      'Dik otur, göğsünü öne çıkar ve tutamaçları kavra.',
      'Kürek kemiklerini birbirine yaklaştırarak tutamaçları karnına doğru '
          'çek; dirsekler gövdene yakın kalsın.',
      'Kollarını kontrollü şekilde uzatarak başlangıç noktasına dön.',
    ],
    tips: [
      'Çekerken geriye yaslanıp belinle güç alma.',
      'Hareketin sonunda kısa bir an dur ve sırtını sık.',
    ],
  ),
  Machine(
    id: 'shoulder-press',
    name: 'Shoulder Press',
    muscleGroup: MuscleGroup.shoulders,
    steps: [
      'Koltuğu, tutamaçlar omuz hizasında olacak şekilde ayarla.',
      'Sırtını pede tam yasla ve tutamaçları kavra.',
      'Nefes vererek tutamaçları dirsekleri tam kilitlemeden yukarı it.',
      'Nefes alarak tutamaçları omuz hizasına kadar kontrollü indir.',
    ],
    tips: [
      'Belini pedden ayırıp öne doğru kavis yapma.',
      'Omuzunda ağrı hissedersen hareket aralığını küçült ve dur.',
    ],
  ),
  Machine(
    id: 'incline-chest-press',
    name: 'Incline Chest Press',
    muscleGroup: MuscleGroup.chest,
    steps: [
      'Koltuğu, tutamaçlar göğsünün üst kısmı hizasına gelecek şekilde ayarla.',
      'Sırtını pede yasla, ayaklarını yere sabitle ve tutamaçları kavra.',
      'Nefes vererek tutamaçları yukarı ve ileri doğru, dirsekleri tam '
          'kilitlemeden it.',
      'Nefes alarak tutamaçları göğüs hizasına kadar kontrollü geri getir.',
    ],
    tips: [
      'Kürek kemiklerini geride tut; omuzların öne kaymasın.',
      'Belini pedden kaldırıp köprü yapma.',
    ],
  ),
  Machine(
    id: 'pec-deck',
    name: 'Pec Deck',
    muscleGroup: MuscleGroup.chest,
    steps: [
      'Koltuğu, tutamaçlar omuz hizasının biraz altında kalacak şekilde ayarla.',
      'Sırtını pede yasla ve kolların yanlarda açıkken tutamaçları kavra.',
      'Dirseklerini hafif bükülü tutarak kollarını göğsünün önünde birleştir.',
      'Göğüs kaslarında gerilmeyi hissederek kollarını kontrollü şekilde '
          'yanlara aç.',
    ],
    tips: [
      'Kolları çok geriye açma; omuz eklemini zorlar.',
      'Hareketi kollarınla değil, göğsünü sıkarak yap.',
    ],
  ),
  Machine(
    id: 'leg-extension',
    name: 'Leg Extension',
    muscleGroup: MuscleGroup.legs,
    steps: [
      'Sırt pedini, dizlerin koltuğun ucuyla aynı hizada olacak şekilde ayarla.',
      'Ayak pedini ayak bileklerinin hemen üstüne gelecek şekilde ayarla.',
      'Yan tutamaçları kavra ve bacaklarını dizleri tam kilitlemeden uzat.',
      'Üstte kısa bir an dur, sonra bacaklarını kontrollü şekilde indir.',
    ],
    tips: [
      'Ağırlığı sallayarak kaldırma; kalçan koltuktan kalkmasın.',
      'Dizinde ağrı hissedersen ağırlığı azalt ve hareket aralığını küçült.',
    ],
  ),
  Machine(
    id: 'lying-leg-curl',
    name: 'Lying Leg Curl',
    muscleGroup: MuscleGroup.legs,
    steps: [
      'Makineye yüzüstü uzan; dizlerin sehpanın ucunun hemen dışında kalsın.',
      'Ayak pedini, aşil tendonunun hemen üstüne gelecek şekilde ayarla.',
      'Ön tutamaçları kavra ve kalçanı sehpaya bastırarak topuklarını '
          'kalçana doğru çek.',
      'Bacaklarını kontrollü şekilde, tamamen düzleşmeden başlangıca indir.',
    ],
    tips: [
      'Çekerken kalçanı sehpadan kaldırma.',
      'İnişi yavaş yap; ağırlığın düşmesine izin verme.',
    ],
  ),
  Machine(
    id: 'hip-adductor',
    name: 'Hip Adductor',
    muscleGroup: MuscleGroup.legs,
    steps: [
      'Koltuğa otur, sırtını pede yasla ve bacak pedlerini iç dizlerine yerleştir.',
      'Başlangıç açıklığını, iç bacakta hafif gerilme hissedecek şekilde ayarla.',
      'Bacaklarını kontrollü şekilde birbirine doğru kapat.',
      'Bacaklarını yavaşça başlangıç açıklığına geri aç.',
    ],
    tips: [
      'Başlangıç açıklığını zorlayarak çok geniş ayarlama.',
      'Gövdeni öne eğip ivme kazanma; sırtın pedde kalsın.',
    ],
  ),
  Machine(
    id: 'hack-squat',
    name: 'Hack Squat',
    muscleGroup: MuscleGroup.legs,
    steps: [
      'Sırtını pede yasla, omuz pedlerinin altına gir ve ayaklarını '
          'platforma omuz genişliğinde koy.',
      'Güvenlik kollarını aç ve dizlerini ayak parmaklarınla aynı yönde '
          'bükerek kontrollü şekilde çömel.',
      'Uyluklar platforma yaklaşık paralel olunca dur.',
      'Topuklarından iterek, dizlerini tam kilitlemeden yukarı kalk.',
      'Set bitince güvenlik kollarını kapat.',
    ],
    tips: [
      'Dizlerin içe çökmesin, topukların platformdan kalkmasın.',
      'Belini ve kalçanı pedden ayırma.',
    ],
  ),
  Machine(
    id: 'lateral-raise',
    name: 'Lateral Raise Makinesi',
    muscleGroup: MuscleGroup.shoulders,
    steps: [
      'Koltuğu, omuzların makinenin dönme noktasıyla aynı hizada olacak '
          'şekilde ayarla.',
      'Kollarını pedlerin içine yerleştir ve tutamaçları hafifçe kavra.',
      'Dirseklerinle iterek kollarını omuz hizasına kadar yanlara kaldır.',
      'Kollarını kontrollü şekilde başlangıç noktasına indir.',
    ],
    tips: [
      'Kollarını omuz hizasından yukarı kaldırma.',
      'Omuzlarını kulaklarına doğru kaldırma, trapez devreye girmesin.',
    ],
  ),
  Machine(
    id: 'rear-delt-fly',
    name: 'Rear Delt Fly (Kablo)',
    muscleGroup: MuscleGroup.shoulders,
    steps: [
      'Kablo makarasını omuz hizasına ayarla ve makineye dönük dur.',
      'Kabloları çaprazlayarak kavra; kolların önde ve dirseklerin hafif '
          'bükülü olsun.',
      'Arka omuzlarını sıkarak kollarını yanlara ve geriye doğru aç.',
      'Kollarını kontrollü şekilde başlangıç noktasına geri getir.',
    ],
    tips: [
      'Gövdeni geriye yatırarak çekme; dik dur.',
      'Hafif ağırlıkla başla, hareketi kürek kemiklerinle değil omuzlarınla yap.',
    ],
  ),
  Machine(
    id: 'biceps-curl',
    name: 'Biceps Curl Makinesi',
    muscleGroup: MuscleGroup.arms,
    steps: [
      'Koltuğu, koltuk altların pedin üst kenarına rahatça oturacak şekilde '
          'ayarla.',
      'Arka kollarını pede tam yasla ve tutamaçları avuç içleri yukarı '
          'bakacak şekilde kavra.',
      'Nefes vererek tutamaçları omuzlarına doğru kıvır.',
      'Nefes alarak kollarını tamamen kilitlemeden kontrollü şekilde indir.',
    ],
    tips: [
      'Dirseklerini pedden kaldırma.',
      'Gövdeni geriye atarak ivme kazanma.',
    ],
  ),
  Machine(
    id: 'triceps-pushdown',
    name: 'Triceps Pushdown',
    muscleGroup: MuscleGroup.arms,
    steps: [
      'Halat ya da düz barı üst makaraya tak ve makineye dönük dur.',
      'Tutamacı kavra; dirseklerin gövdenin yanında, hafif önde olsun.',
      'Nefes vererek kollarını aşağı doğru tamamen uzat.',
      'Nefes alarak tutamacı dirsekler yaklaşık 90 derece bükülene kadar '
          'kontrollü şekilde yukarı bırak.',
    ],
    tips: [
      'Dirseklerin gövdenden ayrılmasın; sadece ön kolun hareket etsin.',
      'Gövdeni öne yatırıp ağırlığı üstüne yüklenerek itme.',
    ],
  ),
];

final Map<String, Machine> _catalogById = {
  for (final machine in machineCatalog) machine.id: machine,
};

/// Katalogda id'ye göre makine arar; yoksa null.
Machine? findCatalogMachine(String id) => _catalogById[id];
