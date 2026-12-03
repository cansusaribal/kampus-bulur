import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ilan.dart';

/// Uygulamanın tüm veritabanı (Cloud Firestore) işlemleri bu sınıfta.
class FirestoreServisi {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ilanlar =>
      _db.collection('ilanlar');
  CollectionReference<Map<String, dynamic>> get _kullanicilar =>
      _db.collection('kullanicilar');
  CollectionReference<Map<String, dynamic>> get _sohbetler =>
      _db.collection('sohbetler');

  // ---------------- İLANLAR ----------------

  /// Tipe göre ilanlar (en yeni üstte). Sıralama uygulamada yapılır,
  /// böylece Firestore'da ek indeks oluşturmaya gerek kalmaz.
  Stream<List<Ilan>> ilanlariGetir(String tip) =>
      _ilanlar.where('tip', isEqualTo: tip).snapshots().map(_listeyeCevir);

  Stream<List<Ilan>> kullaniciIlanlari(String uid) =>
      _ilanlar.where('sahipId', isEqualTo: uid).snapshots().map(_listeyeCevir);

  /// Bu kullanıcının öğrenci numarasıyla eşleşen (bulunmuş) kartlar
  Stream<List<Ilan>> banaAitBulunanKartlar(String uid) => _ilanlar
      .where('eslesenId', isEqualTo: uid)
      .snapshots()
      .map((s) => _listeyeCevir(s).where((i) => !i.teslimEdildi).toList());

  List<Ilan> _listeyeCevir(QuerySnapshot<Map<String, dynamic>> s) {
    final liste = s.docs.map((d) => Ilan.fromDoc(d)).toList();
    liste.sort((a, b) => b.tarih.compareTo(a.tarih));
    return liste;
  }

  Future<String> ilanEkle(Ilan ilan) async {
    final ref = await _ilanlar.add(ilan.toMap());
    return ref.id;
  }

  Future<void> teslimEdildiIsaretle(String ilanId) =>
      _ilanlar.doc(ilanId).update({'teslimEdildi': true});

  Future<void> ilanSil(String ilanId) => _ilanlar.doc(ilanId).delete();

  // ---------------- ÖĞRENCİLER ----------------

  Future<void> ogrenciKaydet({
    required String uid,
    required String adSoyad,
    required String eposta,
    required String ogrenciNo,
    required String bolum,
    required String kampus,
  }) {
    return _kullanicilar.doc(uid).set({
      'adSoyad': adSoyad,
      'eposta': eposta,
      'ogrenciNo': ogrenciNo,
      'bolum': bolum,
      'kampus': kampus,
      'kayitTarihi': FieldValue.serverTimestamp(),
    });
  }

  Future<Ogrenci?> ogrenciGetir(String uid) async {
    final doc = await _kullanicilar.doc(uid).get();
    if (!doc.exists) return null;
    return Ogrenci.fromMap(uid, doc.data()!);
  }

  /// Öğrenci bilgilerini canlı dinler (kayıt tamamlanınca profil kendiliğinden dolar).
  Stream<Ogrenci?> ogrenciAkisi(String uid) =>
      _kullanicilar.doc(uid).snapshots().map(
          (d) => d.exists ? Ogrenci.fromMap(uid, d.data()!) : null);

  Future<String> kullaniciAdi(String uid) async =>
      (await ogrenciGetir(uid))?.adSoyad ?? 'Kullanıcı';

  /// Öğrenci numarasından Beykent öğrencisini bulur (kart eşleştirme).
  Future<Ogrenci?> ogrenciNoIleBul(String ogrenciNo) async {
    final s = await _kullanicilar
        .where('ogrenciNo', isEqualTo: ogrenciNo.trim())
        .limit(1)
        .get();
    if (s.docs.isEmpty) return null;
    return Ogrenci.fromMap(s.docs.first.id, s.docs.first.data());
  }

  /// Bu öğrenci numarası başka bir hesapta kayıtlı mı?
  Future<bool> ogrenciNoKullanimda(String ogrenciNo) async =>
      (await ogrenciNoIleBul(ogrenciNo)) != null;

  /// Sunum/test için örnek ilanlar ekler (sadece geliştirme modunda kullanılır).
  Future<void> demoIlanlariEkle(String uid, String ad) async {
    final simdi = DateTime.now();
    final ornekler = [
      ['bulundu', 'Siyah deri cüzdan', 'İçinde kartlar var, güvenliğe teslim etmedim, bende.', 'Cüzdan', 'Ayazağa-Maslak', 'Kütüphane', 1],
      ['kayip', 'AirPods Pro kutusu', 'Beyaz, üzerinde mavi çıkartma var.', 'Elektronik', 'Ayazağa-Maslak', 'Yemekhane', 3],
      ['bulundu', 'Araba anahtarı (Fiat)', 'Kırmızı anahtarlıklı.', 'Anahtar', 'Ayazağa-Maslak', 'Otopark', 5],
      ['kayip', 'Lacivert sırt çantası', 'İçinde laptop şarj aleti ve defterler var.', 'Çanta', 'Taksim', 'Derslik', 20],
      ['bulundu', 'Veri Yapıları kitabı', 'Sayfalarında notlar var.', 'Kitap / Defter', 'Beylikdüzü', 'Kantin / Kafeterya', 26],
      ['kayip', 'Gri kapüşonlu sweatshirt', 'Beden M, kolunda leke var.', 'Kıyafet', 'Hadımköy', 'Spor Salonu', 48],
    ];
    final batch = _db.batch();
    for (final o in ornekler) {
      batch.set(_ilanlar.doc(), Ilan(
        id: '',
        tip: o[0] as String,
        baslik: o[1] as String,
        aciklama: o[2] as String,
        kategori: o[3] as String,
        kampus: o[4] as String,
        yer: o[5] as String,
        sahipId: uid,
        sahipAdi: ad,
        tarih: simdi.subtract(Duration(hours: o[6] as int)),
      ).toMap());
    }
    await batch.commit();
  }

  // ---------------- MESAJLAŞMA ----------------

  /// İki kişi arasında, bir ilana bağlı sohbeti başlatır (varsa aynısını kullanır).
  Future<String> sohbetBaslat({
    required String ilanId,
    required String ilanBaslik,
    required String aId,
    required String aAd,
    required String bId,
    required String bAd,
  }) async {
    final ids = [aId, bId]..sort();
    final sohbetId = '${ilanId}_${ids[0]}_${ids[1]}';
    await _sohbetler.doc(sohbetId).set({
      'katilimcilar': ids,
      'isimler': {aId: aAd, bId: bAd},
      'ilanId': ilanId,
      'ilanBaslik': ilanBaslik,
    }, SetOptions(merge: true));
    return sohbetId;
  }

  Stream<List<Map<String, dynamic>>> sohbetlerim(String uid) {
    return _sohbetler
        .where('katilimcilar', arrayContains: uid)
        .snapshots()
        .map((s) {
      final liste = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      liste.sort((a, b) {
        final ta = a['sonZaman'] as Timestamp?;
        final tb = b['sonZaman'] as Timestamp?;
        if (ta == null) return 1;
        if (tb == null) return -1;
        return tb.compareTo(ta);
      });
      return liste;
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> mesajlar(String sohbetId) {
    return _sohbetler
        .doc(sohbetId)
        .collection('mesajlar')
        .orderBy('zaman')
        .snapshots();
  }

  Future<void> mesajGonder(
      String sohbetId, String gonderenId, String metin) async {
    final ref = _sohbetler.doc(sohbetId);
    await ref.collection('mesajlar').add({
      'gonderenId': gonderenId,
      'metin': metin,
      'zaman': FieldValue.serverTimestamp(),
    });
    await ref.update({
      'sonMesaj': metin,
      'sonZaman': FieldValue.serverTimestamp(),
    });
  }
}
