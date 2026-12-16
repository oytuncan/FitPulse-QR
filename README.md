# FitPulse QR<img width="1024" height="1024" alt="WhatsApp Image 2026-12-07 at 17 38 56" src="https://github.com/user-attachments/assets/c895aa65-c19d-49d6-a701-fd9dd8209883" />


Spor salonu üyeleri için QR kodla çalışan mobil uygulama. Üyeler salon girişinde ve makinelerde QR kod okutarak giriş yapar, makine kullanım rehberini görür, kişisel rekorlarını kaydeder, kalori ihtiyacını hesaplar ve kazandığı puanlarla ödül alır.

Proje geliştirilirken yazdığımız Medium blog yazılarını inceleyin : 

https://medium.com/@kamilinisvalorant/fitpulse-qr-geli%C5%9Ftirme-g%C3%BCnl%C3%BC%C4%9F%C3%BC-1-i%CC%87skeleti-kurduk-kameray%C4%B1-a%C3%A7t%C4%B1k-8b9ed16c57b0?source=user_profile_page---------2-------------30c80db296ab-------------------------

https://medium.com/@kamilinisvalorant/fitpulse-qr-geli%C5%9Ftirme-g%C3%BCnl%C3%BC%C4%9F%C3%BC-2-makine-rehberi-ki%C5%9Fisel-rekorlar-ve-canl%C4%B1-salon-dolulu%C4%9Fu-f593f9ce9928?source=user_profile_page---------1-------------30c80db296ab-------------------------

https://medium.com/@kamilinisvalorant/fitpulse-qr-geli%C5%9Ftirme-g%C3%BCnl%C3%BC%C4%9F%C3%BC-3-beslenme-asistan%C4%B1-puan-ma%C4%9Fazas%C4%B1-ve-rekorlar%C4%B1m-66b6849169c6?source=user_profile_page---------0-------------30c80db296ab-------------------------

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

