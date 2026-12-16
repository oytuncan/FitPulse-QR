# FitPulse QR

Spor salonu üyeleri için QR kodla çalışan mobil uygulama. Üyeler salon girişinde ve makinelerde QR kod okutarak giriş yapar, makine kullanım rehberini görür, kişisel rekorlarını kaydeder, kalori ihtiyacını hesaplar ve kazandığı puanlarla ödül alır.

Mobil Programlama dersi dönem projesidir. Platform: **Android**.


## Özellikler

- **Kayıt ve giriş:** Firebase Authentication ile e-posta ve şifre.
- **Makine QR:** `fitpulse:machine:<id>` formatındaki kodu okur, makinenin adını, kas grubunu ve doğru form GIF'ini gösterir. Geçersiz kodlar reddedilir.
- **Rekorlarım:** Her makine için kişisel rekor (PR) cihazda saklanır, internet olmadan çalışır.
- **Kalori ve makro asistanı:** Mifflin-St Jeor ile bazal metabolizma, aktivite ve hedefe göre günlük kalori, protein/yağ/karbonhidrat dağılımı.
- **Canlı salon doluluğu:** Kapı QR'ı (`fitpulse:gate:main`) ile giriş/çıkış yapılır, doluluk oranı tüm kullanıcılarda anlık güncellenir.
- **Puan mağazası:** Kullanıcı puan kazanır ve puanıyla ödül alır.

## Kullanılan Teknolojiler

| Alan | Teknoloji |
|---|---|
| Framework | Flutter (Dart) |
| Mimari | MVVM, `provider` ile `ChangeNotifier` |
| Kimlik doğrulama | Firebase Authentication |
| Bulut veritabanı | Cloud Firestore |
| Yerel veritabanı | drift (SQLite) |
| QR okuma | mobile_scanner |

> Not: Android Room yerine Flutter'da eşdeğeri olan drift (SQLite) kullanıldı.

## Mimari

Proje özellik bazlı klasörlere ayrılmıştır. Her özellikte katmanlar şöyledir:

```
lib/
├── core/            # tema, gezinme, ortak bileşenler, sabitler
├── data/local/      # drift veritabanı
└── features/
    ├── auth/
    ├── home/
    ├── machines/
    ├── nutrition/
    ├── rewards/
    ├── profile/
    └── gate_entry/
        ├── model/
        ├── view/
        ├── viewmodel/
        └── repository/
```

Veri akışı: **View → ViewModel → Repository → veri kaynağı (Firestore veya drift)**.

## Veri Modeli (Cloud Firestore)

| Koleksiyon | İçerik |
|---|---|
| `users/<uid>` | Kullanıcının puanı |
| `gyms/main` | Salon adı, kapasite, anlık doluluk (`activeCount`) |
| `entries` | Kapı giriş/çıkış kayıtları |
| `rewards` | Ödül listesi (`name`, `description`, `costPoints`) |
| `redemptions` | Alınan ödüller |

Güvenlik kuralları: kullanıcı yalnızca kendi `users` belgesini okur ve yazar, `rewards` herkese salt okunurdur, `gyms` belgesinde yalnızca `activeCount` 0 ile kapasite arasında güncellenebilir.

## QR Kod Formatları

| Kod | Anlamı |
|---|---|
| `fitpulse:machine:<id>` | Makine, örn. `fitpulse:machine:chest-press` |
| `fitpulse:gate:main` | Salon ana kapısı |

QR kodları herhangi bir QR üretici ile bu metinlerden oluşturulabilir.

## Kurulum

**Gereksinimler:** Flutter SDK, Android Studio (Android SDK ile), Android telefon veya emülatör.

```bash
git clone https://github.com/oytuncan/FitPulse-QR.git
cd FitPulse-QR
flutter pub get
flutter run -d <cihaz-id>
```

Bağlı cihazları görmek için `flutter devices` komutunu kullan.

**Firebase:** Uygulama kendi Firebase projesine bağlıdır. Projeyi kendi hesabınla çalıştırmak istersen:

1. Firebase konsolunda yeni bir proje aç, **Authentication** (E-posta/Şifre) ve **Cloud Firestore**'u etkinleştir.
2. `flutterfire configure` komutuyla projeyi bağla (`lib/firebase_options.dart` yeniden oluşur).
3. Firestore'a `gyms/main` belgesini (`name`, `capacity`, `activeCount`) ve `rewards` belgelerini ekle.
4. Güvenlik kurallarını yukarıdaki özetle uyumlu olacak şekilde yayınla.

Kamera izni ilk açılışta istenir.

## Bilinen Sınırlamalar

- Puan ve doluluk hesabı istemci tarafında yapılıyor. Gerçek bir sistemde bu işlemler Cloud Functions ile sunucuda yapılmalıdır.
- Rekorlar ve kalori profili yalnızca cihazda saklanır, başka cihaza taşınmaz.
- Sadece Android hedeflenmiştir.
- [Makine sayısı ve eklenmeyen özellikler varsa buraya ekle]

## Geliştirme Süreci

Planlama ve kod üretiminde yapay zeka araçları (Claude ve Claude Code) kullanıldı. Kurulum, Firebase yapılandırması, Git/GitHub akışı, test ve entegrasyon geliştirici tarafından yürütüldü.

