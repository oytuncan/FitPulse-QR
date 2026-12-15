import 'workout_program.dart';

// Hazır antrenman programları: Başlangıç, Orta ve Zor. İnternet gerektirmez.
// Makine hareketleri `machineCatalog` id'lerini kullanır; katalogda olmayan
// hareketler serbest ağırlık / vücut ağırlığı olarak eklenir. Makine
// kataloğunda olduğu gibi ağırlık önerisi bilerek verilmez.

// Serbest hareket adları: aynı hareket her yerde aynı adla görünsün.
const _barbellSquat = 'Barbell Squat';
const _gobletSquat = 'Goblet Squat (Dumbbell)';
const _deadlift = 'Deadlift';
const _romanianDeadlift = 'Romanian Deadlift';
const _bulgarianSplitSquat = 'Bulgarian Split Squat';
const _hipThrust = 'Hip Thrust';
const _gluteBridge = 'Glute Bridge';
const _calfRaise = 'Ayakta Calf Raise';
const _overheadPress = 'Overhead Press (Barbell)';
const _inclineDumbbellPress = 'Incline Dumbbell Press';
const _dips = 'Dips';
const _pullUp = 'Barfiks (Pull-up)';
const _barbellRow = 'Barbell Row';
const _dumbbellRow = 'Tek Kol Dumbbell Row';
const _hammerCurl = 'Hammer Curl';
const _plank = 'Plank';
const _hangingKneeRaise = 'Asılı Diz Çekme';
const _hangingLegRaise = 'Asılı Bacak Kaldırma';

/// Her seviyede geçerli güvenlik kuralları; programın kendi kurallarından
/// sonra gösterilir.
const List<String> generalGuidelines = [
  'Her antrenmana 5-10 dakika hafif kardiyo ve ilk harekette 1-2 hafif '
      'ısınma setiyle başla.',
  'Form ağırlıktan önce gelir: makine hareketlerinde rehbere göz at.',
  'Keskin ya da eklem ağrısı hissedersen hareketi bırak. Bir sağlık sorunun '
      'varsa programa başlamadan önce doktoruna danış.',
];

const List<WorkoutProgram> workoutPrograms = [
  WorkoutProgram(
    level: ProgramLevel.beginner,
    name: 'Tüm Vücut',
    daysPerWeek: 3,
    sessionMinutes: 45,
    description: 'Salona yeni başlayanlar için. Her antrenmanda tüm vücut '
        'çalışılır; hareketlerin çoğu makinede yapıldığı için formu öğrenmek '
        'kolaydır.',
    schedule: 'A ve B günlerini sırayla yap, aralarında en az bir gün dinlen: '
        'bir hafta A-B-A (ör. Pazartesi, Çarşamba, Cuma), ertesi hafta B-A-B.',
    days: [
      ProgramDay(
        title: 'Gün A · Tüm Vücut',
        exercises: [
          ProgramExercise.machine('leg-press',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('chest-press',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('lat-pulldown',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('shoulder-press',
              sets: 2, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('lying-leg-curl',
              sets: 2, reps: '10-12', restSeconds: 60),
          ProgramExercise.free(_plank,
              sets: 2, reps: '20-30 sn', restSeconds: 45),
        ],
      ),
      ProgramDay(
        title: 'Gün B · Tüm Vücut',
        exercises: [
          ProgramExercise.free(_gobletSquat,
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('incline-chest-press',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('seated-row',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('leg-extension',
              sets: 2, reps: '10-12', restSeconds: 60),
          ProgramExercise.free(_gluteBridge,
              sets: 2, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('biceps-curl',
              sets: 2, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('triceps-pushdown',
              sets: 2, reps: '10-12', restSeconds: 60),
        ],
      ),
    ],
    guidelines: [
      'Son 2-3 tekrarı zorlayacak ama formunu bozmayacak bir ağırlık seç.',
      'Bir hareketin tüm setlerinde 12 tekrara ulaşınca o hareketin ağırlığını '
          'bir kademe artır.',
      'İlk 2 hafta 2 setle başlayıp vücudun alıştıkça 3 sete çıkabilirsin.',
    ],
  ),
  WorkoutProgram(
    level: ProgramLevel.intermediate,
    name: 'Üst / Alt Bölünme',
    daysPerWeek: 4,
    sessionMinutes: 60,
    description: 'En az 3-6 aydır düzenli çalışanlar için. Üst ve alt vücut '
        'ayrı günlerde, her biri haftada iki kez çalışılır; serbest ağırlık '
        'hareketleri programa girer.',
    schedule: 'Üst A, Alt A, dinlenme, Üst B, Alt B, iki gün dinlenme '
        '(ör. Pazartesi, Salı, Perşembe, Cuma).',
    days: [
      ProgramDay(
        title: 'Üst A · Göğüs, Sırt, Omuz, Kol',
        exercises: [
          ProgramExercise.machine('bench-press',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('seated-row',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('shoulder-press',
              sets: 3, reps: '8-12', restSeconds: 90),
          ProgramExercise.machine('pec-deck',
              sets: 3, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('biceps-curl',
              sets: 3, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('triceps-pushdown',
              sets: 3, reps: '10-12', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Alt A · Bacak ve Karın',
        exercises: [
          ProgramExercise.free(_barbellSquat,
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.free(_romanianDeadlift,
              sets: 3, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('leg-press',
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('lying-leg-curl',
              sets: 3, reps: '10-12', restSeconds: 60),
          ProgramExercise.free(_calfRaise,
              sets: 3, reps: '12-15', restSeconds: 60),
          ProgramExercise.free(_plank,
              sets: 3, reps: '30-45 sn', restSeconds: 45),
        ],
      ),
      ProgramDay(
        title: 'Üst B · Göğüs, Sırt, Omuz',
        exercises: [
          ProgramExercise.machine('incline-chest-press',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('lat-pulldown',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.free(_dumbbellRow,
              sets: 3, reps: '10-12', restSeconds: 90, note: 'Her kol için'),
          ProgramExercise.machine('lateral-raise',
              sets: 3, reps: '12-15', restSeconds: 60),
          ProgramExercise.machine('rear-delt-fly',
              sets: 3, reps: '12-15', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Alt B · Bacak ve Karın',
        exercises: [
          ProgramExercise.machine('hack-squat',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.free(_bulgarianSplitSquat,
              sets: 3, reps: '10-12', restSeconds: 90,
              note: 'Her bacak için'),
          ProgramExercise.free(_hipThrust,
              sets: 3, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('leg-extension',
              sets: 3, reps: '12-15', restSeconds: 60),
          ProgramExercise.machine('hip-adductor',
              sets: 3, reps: '12-15', restSeconds: 60),
          ProgramExercise.free(_hangingKneeRaise,
              sets: 3, reps: '12-15', restSeconds: 60),
        ],
      ),
    ],
    guidelines: [
      'Setleri, bitirdiğinde 1-2 tekrar daha yapabilecek kadar zorlayarak yap.',
      'Bir hareketin tüm setlerinde üst tekrar sınırına ulaşınca ağırlığı '
          'artır ve alt sınırdan yeniden başla.',
      'Ana hareketlerde (ilk iki hareket) haftalık ilerlemeni Rekorlarım '
          'ekranından takip et.',
    ],
  ),
  WorkoutProgram(
    level: ProgramLevel.advanced,
    name: 'İtiş / Çekiş / Bacak',
    daysPerWeek: 6,
    sessionMinutes: 75,
    description: 'En az 1 yıldır düzenli çalışanlar için. Her kas grubu '
        'haftada iki kez, yüksek hacimle çalışılır; ağır serbest ağırlık '
        'hareketleri programın temelidir.',
    schedule: 'İtiş A, Çekiş A, Bacak A, İtiş B, Çekiş B, Bacak B ve bir gün '
        'dinlenme. Haftada 5 gün çalışacaksan aynı sırayla devam et; döngü '
        'haftalar arasında kayar.',
    days: [
      ProgramDay(
        title: 'İtiş A · Göğüs, Omuz, Arka Kol',
        exercises: [
          ProgramExercise.machine('bench-press',
              sets: 4, reps: '6-8', restSeconds: 150),
          ProgramExercise.free(_inclineDumbbellPress,
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('shoulder-press',
              sets: 4, reps: '8-10', restSeconds: 90),
          ProgramExercise.machine('lateral-raise',
              sets: 4, reps: '12-15', restSeconds: 60),
          ProgramExercise.machine('triceps-pushdown',
              sets: 4, reps: '10-12', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Çekiş A · Sırt, Arka Omuz, Ön Kol',
        exercises: [
          ProgramExercise.free(_deadlift,
              sets: 4, reps: '6', restSeconds: 180),
          ProgramExercise.free(_pullUp,
              sets: 4, reps: '6-10', restSeconds: 120,
              note: 'Zorlanırsan Lat Pulldown ile değiştir'),
          ProgramExercise.machine('seated-row',
              sets: 4, reps: '8-10', restSeconds: 90),
          ProgramExercise.machine('rear-delt-fly',
              sets: 4, reps: '12-15', restSeconds: 60),
          ProgramExercise.machine('biceps-curl',
              sets: 4, reps: '10-12', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Bacak A · Ön Bacak Ağırlıklı',
        exercises: [
          ProgramExercise.free(_barbellSquat,
              sets: 4, reps: '6-8', restSeconds: 180),
          ProgramExercise.free(_romanianDeadlift,
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.machine('leg-press',
              sets: 4, reps: '10-12', restSeconds: 90),
          ProgramExercise.machine('lying-leg-curl',
              sets: 4, reps: '10-12', restSeconds: 60),
          ProgramExercise.free(_calfRaise,
              sets: 4, reps: '12-15', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'İtiş B · Omuz, Göğüs, Arka Kol',
        exercises: [
          ProgramExercise.free(_overheadPress,
              sets: 4, reps: '6-8', restSeconds: 150),
          ProgramExercise.machine('incline-chest-press',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.free(_dips,
              sets: 4, reps: '8-12', restSeconds: 90,
              note: 'Zorlanırsan Chest Press ile değiştir'),
          ProgramExercise.machine('pec-deck',
              sets: 4, reps: '10-12', restSeconds: 60),
          ProgramExercise.machine('lateral-raise',
              sets: 4, reps: '12-15', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Çekiş B · Sırt, Arka Omuz, Ön Kol',
        exercises: [
          ProgramExercise.free(_barbellRow,
              sets: 4, reps: '6-8', restSeconds: 150),
          ProgramExercise.machine('lat-pulldown',
              sets: 4, reps: '8-10', restSeconds: 90),
          ProgramExercise.free(_dumbbellRow,
              sets: 4, reps: '10-12', restSeconds: 90, note: 'Her kol için'),
          ProgramExercise.machine('rear-delt-fly',
              sets: 4, reps: '12-15', restSeconds: 60),
          ProgramExercise.free(_hammerCurl,
              sets: 4, reps: '10-12', restSeconds: 60),
        ],
      ),
      ProgramDay(
        title: 'Bacak B · Arka Bacak ve Kalça Ağırlıklı',
        exercises: [
          ProgramExercise.machine('hack-squat',
              sets: 4, reps: '8-10', restSeconds: 120),
          ProgramExercise.free(_bulgarianSplitSquat,
              sets: 4, reps: '8-10', restSeconds: 90,
              note: 'Her bacak için'),
          ProgramExercise.free(_hipThrust,
              sets: 4, reps: '8-12', restSeconds: 90),
          ProgramExercise.machine('leg-extension',
              sets: 4, reps: '12-15', restSeconds: 60),
          ProgramExercise.machine('hip-adductor',
              sets: 4, reps: '12-15', restSeconds: 60),
          ProgramExercise.free(_hangingLegRaise,
              sets: 4, reps: '10-15', restSeconds: 60),
        ],
      ),
    ],
    guidelines: [
      'Ağır ana hareketlerde (ilk hareket) setleri 1-2 tekrar yedekte bitir; '
          'yardımcı hareketlerde son sete kadar zorlayabilirsin.',
      'Ağır setlerde bench press ve squat için mutlaka yardımcı (spotter) iste.',
      'Her 6-8 haftada bir, setleri yarıya indirdiğin hafif bir hafta yap.',
      'Uykun ve beslenmen bu hacmi kaldıramıyorsa Orta seviyeye dön.',
    ],
  ),
];
