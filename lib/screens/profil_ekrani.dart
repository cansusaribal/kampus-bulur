import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/ilan.dart';
import '../sabitler.dart';
import '../services/firestore_servisi.dart';
import '../widgets/ilan_karti.dart';

class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key});

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  final _kullanici = FirebaseAuth.instance.currentUser!;
  final _servis = FirestoreServisi();
  late final Stream<Ogrenci?> _ogrenci;
  late final Stream<List<Ilan>> _ilanlarim;

  @override
  void initState() {
    super.initState();
    _ogrenci = _servis.ogrenciAkisi(_kullanici.uid);
    _ilanlarim = _servis.kullaniciIlanlari(_kullanici.uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'Demo ilanları ekle',
              icon: const Icon(Icons.playlist_add),
              onPressed: () async {
                final ad = await _servis.kullaniciAdi(_kullanici.uid);
                await _servis.demoIlanlariEkle(_kullanici.uid, ad);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('6 örnek ilan eklendi')));
                }
              },
            ),
          IconButton(
            tooltip: 'Çıkış yap',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<Ilan>>(
        stream: _ilanlarim,
        builder: (context, snapshot) {
          final ilanlar = snapshot.data ?? [];
          final aktif = ilanlar.where((i) => !i.teslimEdildi).length;
          final teslim = ilanlar.length - aktif;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              StreamBuilder<Ogrenci?>(
                stream: _ogrenci,
                builder: (context, s) => _OgrenciKarti(
                  ogrenci: s.data,
                  eposta: _kullanici.email ?? '',
                  dogrulandi: _kullanici.emailVerified,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _Sayac(sayi: ilanlar.length, etiket: 'Toplam ilan'),
                    const SizedBox(width: 12),
                    _Sayac(sayi: aktif, etiket: 'Aktif'),
                    const SizedBox(width: 12),
                    _Sayac(sayi: teslim, etiket: 'Teslim edildi'),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Text('İlanlarım',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              if (!snapshot.hasData)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (ilanlar.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Henüz ilan vermedin')),
                )
              else
                for (final ilan in ilanlar) IlanKarti(ilan: ilan),
            ],
          );
        },
      ),
    );
  }
}

/// OBS'deki öğrenci bilgilerine benzeyen dijital öğrenci kartı.
class _OgrenciKarti extends StatelessWidget {
  final Ogrenci? ogrenci;
  final String eposta;
  final bool dogrulandi;
  const _OgrenciKarti(
      {required this.ogrenci, required this.eposta, required this.dogrulandi});

  @override
  Widget build(BuildContext context) {
    final o = ogrenci;
    const beyaz70 = TextStyle(color: Colors.white70, fontSize: 12);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [anaRenk, Color(0xFF1D4E9E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance, color: vurguRenk),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('İSTANBUL BEYKENT ÜNİVERSİTESİ',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
              ),
              if (dogrulandi)
                const Icon(Icons.verified, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Text(
                  (o?.adSoyad.isNotEmpty ?? false) ? o!.adSoyad[0] : '?',
                  style: const TextStyle(
                      fontSize: 26,
                      color: anaRenk,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o?.adSoyad ?? '...',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    Text(eposta, style: beyaz70),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _KartAlani(baslik: 'ÖĞRENCİ NO', deger: o?.ogrenciNo ?? '-'),
              _KartAlani(baslik: 'BÖLÜM', deger: o?.bolum ?? '-'),
              _KartAlani(baslik: 'KAMPÜS', deger: o?.kampus ?? '-'),
            ],
          ),
        ],
      ),
    );
  }
}

class _KartAlani extends StatelessWidget {
  final String baslik;
  final String deger;
  const _KartAlani({required this.baslik, required this.deger});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik,
              style: const TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 2),
          Text(deger,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Sayac extends StatelessWidget {
  final int sayi;
  final String etiket;
  const _Sayac({required this.sayi, required this.etiket});

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: renkler.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text('$sayi',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: renkler.primary)),
            Text(etiket, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
