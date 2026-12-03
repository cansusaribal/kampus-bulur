# Kampüs Bulur – Kampüs Kayıp Eşya Uygulaması

Beykent Üniversitesi öğrencilerine özel bir kayıp eşya uygulaması. Kampüste bir eşyasını kaybeden ya da bir eşya bulan öğrenci ilan verir. Bulunan bir öğrenci kartı ise sahibine **otomatik olarak** ulaşır.

| | |
|---|---|
| **Öğrenci** | Cansu Sarıbal · 2303022032 |
| **Bölüm** | Bilgisayar Mühendisliği, İstanbul Beykent Üniversitesi |
| **Ders** | Mobil Uygulama Geliştirme · Final Projesi |
| **Dersin Öğretim Üyesi** | Fuat Candan |
| **Teknoloji** | Flutter 3.47 · Dart 3.13 · Firebase (Auth + Cloud Firestore) · OpenStreetMap Nominatim API |

---

## Ekran görüntüleri

<p align="center">
  <img src="docs/ekranlar/giris.png" width="200" alt="Giriş">
  <img src="docs/ekranlar/kayit.png" width="200" alt="Kayıt">
  <img src="docs/ekranlar/ilanlar.png" width="200" alt="İlanlar">
  <img src="docs/ekranlar/detay.png" width="200" alt="İlan detayı">
</p>
<p align="center">
  <img src="docs/ekranlar/ilanver.png" width="200" alt="İlan ver">
  <img src="docs/ekranlar/kategori.png" width="200" alt="Kategoriler">
  <img src="docs/ekranlar/profil.png" width="200" alt="Profil ve öğrenci kartı">
</p>

---

## Neden bu uygulama?

Kampüste bir şey kaybolduğunda öğrenciler bölüm gruplarına yazıyor, güvenliğe soruyor ya da sosyal medyada paylaşıyor. Bilgi dağınık kalıyor ve aranamıyor. Bir eşyayı bulan kişi de eşyanın kime ait olduğunu bilmiyor.

Kampüs Bulur bu ilanları tek bir yerde topluyor. Uygulamayı sadece Beykent öğrencileri kullanabiliyor.

## Özellikler

- **Sadece Beykent öğrencileri:** Kayıt sadece `beykent.edu.tr` ile biten e-posta adresleriyle yapılabiliyor.
- **Akıllı kart eşleştirme:** Bulunan bir öğrenci kartı için ilan verilince karttaki numara kayıtlı öğrencilerde aranıyor. Numara eşleşirse kartın sahibine otomatik mesaj gidiyor ve ana sayfasında yeşil bir uyarı çıkıyor.
- **Dört kampüs:** Ayazağa-Maslak, Taksim, Beylikdüzü ve Hadımköy kampüsleri tanımlı. İlanlar kampüse ve kategoriye göre filtrelenebiliyor, ayrıca aranabiliyor.
- **Kayıp ve bulunan ilanlar:** İki ayrı sekmede gösteriliyor. İlanlara fotoğraf, kategori, yer ve açıklama eklenebiliyor.
- **GPS ve adres:** İlana telefonun konumu eklenebiliyor. Koordinat OpenStreetMap API'siyle okunabilir bir adrese çevriliyor ve haritada açılabiliyor.
- **Uygulama içi mesajlaşma:** Kullanıcılar telefon numarası paylaşmadan, gerçek zamanlı mesajlaşarak anlaşabiliyor.
- **Dijital öğrenci kartı:** Profilde OBS benzeri bir öğrenci kartı ve canlı ilan sayaçları (aktif / teslim edilen) var.
- **Gizlilik:** İlanlarda kart numarası kısmen gizleniyor (`2303****32`). Veriye erişimi sunucu tarafındaki Firestore güvenlik kuralları sınırlıyor.

> **Neden OBS'ye bağlanmadı?** Üniversitenin öğrenci bilgi sisteminin dışarıya açık, belgelenmiş bir API'si yok. Öğrenciden OBS şifresi istemek de güvenlik açısından doğru olmaz. Bu yüzden doğrulama okul e-postası ve öğrenci numarasıyla yapılıyor.

---

## Kullanılan teknolojiler

| Katman | Teknoloji | Ne için |
|---|---|---|
| Arayüz | Flutter, Material 3 | Tek kod tabanıyla Android, iOS ve web |
| Dil | Dart (null safety, async/await) | Uygulama mantığı |
| Kimlik doğrulama | `firebase_auth` | E-posta ve şifreyle giriş/kayıt |
| Veritabanı | `cloud_firestore` | İlanlar, öğrenciler, sohbetler (gerçek zamanlı) |
| Harici API | OpenStreetMap Nominatim (`http`) | GPS koordinatını adrese çevirme (anahtar gerektirmez) |
| Konum | `geolocator` | Telefonun GPS konumu |
| Fotoğraf | `image_picker` | Galeriden/kameradan fotoğraf (Base64 olarak saklanır) |
| Harita | `url_launcher` | Konumu OpenStreetMap'te açma |

### Servisler ve anahtarlar

| Servis | Bağlantı | Anahtar / token |
|---|---|---|
| Firebase Auth + Firestore | `Firebase.initializeApp()` | `flutterfire configure` ile üretilen `lib/firebase_options.dart` |
| Nominatim API | `GET https://nominatim.openstreetmap.org/reverse` | Gerekmiyor (ücretsiz, açık servis) |
| Konum, kamera | İşletim sistemi | Kullanıcıdan çalışma anında izin alınıyor |

> Firebase'in istemci anahtarı (`apiKey`) gizli bir şifre değildir, sadece projeyi tanımlar. Verinin asıl korunması [`firestore.rules`](firestore.rules) dosyasındaki güvenlik kurallarıyla sağlanır.

---

## Mimari

```
Ekranlar (screens/)  ──►  FirestoreServisi  ──►  Firebase Auth / Cloud Firestore
        │                                         
        └──────────────►  KonumServisi      ──►  OpenStreetMap Nominatim API
```

- Ekranlar veritabanına doğrudan erişmiyor. Bütün okuma ve yazma işlemleri `FirestoreServisi` sınıfından geçiyor. Böylece veritabanı değişirse sadece bu sınıfın değişmesi yetiyor.
- Listeler `StreamBuilder` ile Firestore'u dinliyor. Yeni bir ilan ya da mesaj geldiğinde ekran kendiliğinden güncelleniyor.
- Uygulama açılırken `authStateChanges()` dinleniyor. Kullanıcı giriş yapmışsa ana sayfa, yapmamışsa giriş ekranı açılıyor.

### Klasör yapısı

```
lib/
├── main.dart                     # Firebase başlatma, tema, giriş yönlendirmesi
├── firebase_options.dart         # flutterfire configure çıktısı
├── sabitler.dart                 # Kampüsler, kategoriler, e-posta kontrolü, numara gizleme
├── models/
│   └── ilan.dart                 # Ilan ve Ogrenci veri sınıfları
├── services/
│   ├── firestore_servisi.dart    # Tüm veritabanı işlemleri ve kart eşleştirme
│   └── konum_servisi.dart        # Nominatim API ile adres çözümleme
├── screens/
│   ├── giris_ekrani.dart         # Giriş ve kayıt
│   ├── ana_sayfa.dart            # Alt menü (İlanlar, İlan Ver, Mesajlar, Profil)
│   ├── ilanlar_ekrani.dart       # Kayıp/Bulunan sekmeleri, arama, filtreler
│   ├── ilan_detay_ekrani.dart    # İlan detayı, harita, mesaj, teslim/sil
│   ├── ilan_ekle_ekrani.dart     # İlan formu, fotoğraf, GPS, kart eşleştirme
│   ├── mesajlar_ekrani.dart      # Sohbet listesi
│   ├── sohbet_ekrani.dart        # Gerçek zamanlı mesajlaşma
│   └── profil_ekrani.dart        # Dijital öğrenci kartı, sayaçlar, ilanlarım
└── widgets/
    └── ilan_karti.dart           # Listede kullanılan ilan kartı
test/
└── widget_test.dart              # Birim testleri
firestore.rules                   # Firestore güvenlik kuralları
```

---

## Veritabanı yapısı (Cloud Firestore)

| Koleksiyon | Alanlar |
|---|---|
| `kullanicilar/{uid}` | `adSoyad`, `eposta`, `ogrenciNo`, `bolum`, `kampus`, `kayitTarihi` |
| `ilanlar/{id}` | `tip` (kayip/bulundu), `baslik`, `aciklama`, `kategori`, `kampus`, `yer`, `sahipId`, `sahipAdi`, `fotoBase64`, `konum` (GeoPoint), `konumAdresi`, `tarih`, `teslimEdildi`, `kartNo`, `eslesenId` |
| `sohbetler/{id}` | `katilimcilar`, `isimler`, `ilanId`, `ilanBaslik`, `sonMesaj`, `sonZaman` |
| `sohbetler/{id}/mesajlar/{id}` | `gonderenId`, `metin`, `zaman` |

### Akıllı eşleştirme

Bulunan kartın numarası, kullanıcıların öğrenci numarasıyla tek bir sorguda karşılaştırılıyor:

```dart
Future<Ogrenci?> ogrenciNoIleBul(String ogrenciNo) async {
  final s = await _kullanicilar
      .where('ogrenciNo', isEqualTo: ogrenciNo.trim())
      .limit(1)
      .get();
  if (s.docs.isEmpty) return null;
  return Ogrenci.fromMap(s.docs.first.id, s.docs.first.data());
}
```

Eşleşme bulunursa ilanın `eslesenId` alanına kart sahibinin kimliği yazılıyor ve kart sahibine otomatik bir sohbet mesajı gönderiliyor.

### Güvenlik kuralları

- Giriş yapmayan kullanıcı hiçbir veriyi okuyamıyor.
- Bir ilanı sadece onu veren kişi güncelleyebiliyor ya da silebiliyor.
- Bir sohbeti ve mesajlarını sadece sohbetteki iki kişi okuyabiliyor.

Kuralların tamamı [`firestore.rules`](firestore.rules) dosyasında.

---

## Kurulum ve çalıştırma

**Gerekenler:** Flutter SDK (3.47 veya üstü), Android Studio ya da VS Code (Flutter eklentisiyle), bir Android emülatörü veya Chrome.

```bash
# 1. Projeyi indir
git clone https://github.com/cansusaribal/kampus-bulur.git
cd kampus-bulur

# 2. Paketleri yükle
flutter pub get

# 3. Çalıştır
flutter run                # bağlı cihaz veya emülatör
flutter run -d chrome      # web
```

Proje, geliştirme için kullanılan Firebase projesine (`kampus-bulur`) bağlı olarak gelir. Kendi Firebase projenizi kullanmak isterseniz:

1. [Firebase Console](https://console.firebase.google.com)'da yeni bir proje açın.
2. **Authentication → Sign-in method** bölümünde *Email/Password*'ü etkinleştirin.
3. **Firestore Database** oluşturun. **Rules** sekmesine `firestore.rules` dosyasının içeriğini yapıştırıp yayınlayın.
4. Projeyi uygulamaya bağlayın:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android,web
   ```

### APK oluşturma

```bash
flutter build apk --debug
# Çıktı: build/app/outputs/flutter-apk/app-debug.apk
```

### Testler

```bash
flutter test
```

Testler Beykent e-posta kontrolünü ve öğrenci numarasının gizlenmesini doğruluyor.

---

## Denenecek senaryo

1. **A hesabıyla** Beykent e-postası ve öğrenci numarasıyla kayıt olun.
2. Çıkış yapıp **B hesabıyla** kayıt olun.
3. B hesabında **İlan Ver → Buldum → Öğrenci Kartı** seçin. Karttaki numara alanına A'nın öğrenci numarasını yazıp yayınlayın. *"Kartın sahibi bulundu"* penceresi çıkar.
4. A hesabıyla tekrar giriş yapın. İlanlar ekranının üstünde yeşil uyarı görünür ve **Mesajlar**'da otomatik mesaj durur.
5. B hesabıyla ilanı **Teslim edildi** olarak işaretleyin. İlan listeden kalkar.

---

## Geliştirilebilecekler

- Yeni mesaj ve eşleşmeler için Firebase Cloud Messaging ile anlık bildirim
- Fotoğrafları Firebase Storage'a taşıma (şu an küçültülüp Base64 olarak belgede saklanıyor)
- Kampüs haritası üzerinde ilanları gösterme
- Güvenlik birimi için yönetici paneli ve teslim alma noktası
- iOS derlemesi ve mağaza yayını

---

Bu proje İstanbul Beykent Üniversitesi *Mobil Uygulama Geliştirme* dersi final projesi olarak hazırlanmıştır.
