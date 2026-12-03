import 'package:cloud_firestore/cloud_firestore.dart';

/// Bir kayıp ya da bulunan eşya ilanı.
class Ilan {
  final String id;
  final String tip; // 'kayip' veya 'bulundu'
  final String baslik;
  final String aciklama;
  final String kategori;
  final String kampus;
  final String yer;
  final String sahipId;
  final String sahipAdi;
  final String? fotoBase64;
  final GeoPoint? konum;
  /// OpenStreetMap API'den gelen okunabilir adres
  final String? konumAdresi;
  final DateTime tarih;
  final bool teslimEdildi;

  /// Bulunan öğrenci kartının üzerindeki numara (sadece "Öğrenci Kartı" ilanlarında)
  final String? kartNo;

  /// Kart numarası bir Beykent öğrencisiyle eşleşirse o öğrencinin id'si
  final String? eslesenId;

  Ilan({
    required this.id,
    required this.tip,
    required this.baslik,
    required this.aciklama,
    required this.kategori,
    required this.kampus,
    required this.yer,
    required this.sahipId,
    required this.sahipAdi,
    required this.tarih,
    this.fotoBase64,
    this.konum,
    this.konumAdresi,
    this.teslimEdildi = false,
    this.kartNo,
    this.eslesenId,
  });

  bool get kayipMi => tip == 'kayip';

  factory Ilan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Ilan(
      id: doc.id,
      tip: d['tip'] ?? 'kayip',
      baslik: d['baslik'] ?? '',
      aciklama: d['aciklama'] ?? '',
      kategori: d['kategori'] ?? 'Diğer',
      kampus: d['kampus'] ?? '',
      yer: d['yer'] ?? 'Diğer',
      sahipId: d['sahipId'] ?? '',
      sahipAdi: d['sahipAdi'] ?? 'Kullanıcı',
      fotoBase64: d['fotoBase64'],
      konum: d['konum'] as GeoPoint?,
      konumAdresi: d['konumAdresi'],
      tarih: (d['tarih'] as Timestamp?)?.toDate() ?? DateTime.now(),
      teslimEdildi: d['teslimEdildi'] ?? false,
      kartNo: d['kartNo'],
      eslesenId: d['eslesenId'],
    );
  }

  Map<String, dynamic> toMap() => {
        'tip': tip,
        'baslik': baslik,
        'aciklama': aciklama,
        'kategori': kategori,
        'kampus': kampus,
        'yer': yer,
        'sahipId': sahipId,
        'sahipAdi': sahipAdi,
        'fotoBase64': fotoBase64,
        'konum': konum,
        'konumAdresi': konumAdresi,
        'tarih': Timestamp.fromDate(tarih),
        'teslimEdildi': teslimEdildi,
        'kartNo': kartNo,
        'eslesenId': eslesenId,
      };
}

/// Beykent öğrencisi profili (OBS bilgilerine benzer).
class Ogrenci {
  final String uid;
  final String adSoyad;
  final String eposta;
  final String ogrenciNo;
  final String bolum;
  final String kampus;

  Ogrenci({
    required this.uid,
    required this.adSoyad,
    required this.eposta,
    required this.ogrenciNo,
    required this.bolum,
    required this.kampus,
  });

  factory Ogrenci.fromMap(String uid, Map<String, dynamic> d) => Ogrenci(
        uid: uid,
        adSoyad: d['adSoyad'] ?? 'Kullanıcı',
        eposta: d['eposta'] ?? '',
        ogrenciNo: d['ogrenciNo'] ?? '',
        bolum: d['bolum'] ?? '',
        kampus: d['kampus'] ?? '',
      );
}
