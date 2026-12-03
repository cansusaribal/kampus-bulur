import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ilan.dart';
import '../sabitler.dart';
import '../services/firestore_servisi.dart';
import '../services/konum_servisi.dart';

class IlanEkleEkrani extends StatefulWidget {
  const IlanEkleEkrani({super.key});

  @override
  State<IlanEkleEkrani> createState() => _IlanEkleEkraniState();
}

class _IlanEkleEkraniState extends State<IlanEkleEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _baslikController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _kartNoController = TextEditingController();
  final _servis = FirestoreServisi();

  String _tip = 'kayip';
  String? _kategori;
  String? _kampus;
  String? _yer;
  String? _fotoBase64;
  GeoPoint? _konum;
  String? _konumAdresi;
  bool _konumAliniyor = false;
  bool _kaydediliyor = false;

  bool get _kartBulundu =>
      _tip == 'bulundu' && _kategori == ogrenciKartiKategorisi;

  @override
  void initState() {
    super.initState();
    // Varsayılan kampüs: öğrencinin kendi kampüsü
    _servis.ogrenciGetir(FirebaseAuth.instance.currentUser!.uid).then((o) {
      if (mounted && o != null && kampusler.contains(o.kampus)) {
        setState(() => _kampus ??= o.kampus);
      }
    });
  }

  @override
  void dispose() {
    _baslikController.dispose();
    _aciklamaController.dispose();
    _kartNoController.dispose();
    super.dispose();
  }

  void _mesaj(String metin) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(metin)));
  }

  /// Fotoğrafı küçültüp Base64 metne çevirir ve Firestore'a bu şekilde kaydeder.
  Future<void> _fotoSec(ImageSource kaynak) async {
    final dosya = await ImagePicker()
        .pickImage(source: kaynak, maxWidth: 800, imageQuality: 50);
    if (dosya == null) return;
    final baytlar = await dosya.readAsBytes();
    if (baytlar.length > 700 * 1024) {
      _mesaj('Fotoğraf çok büyük, başka bir fotoğraf seçin.');
      return;
    }
    setState(() => _fotoBase64 = base64Encode(baytlar));
  }

  void _fotoKaynagiSor() {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamera ile çek'),
              onTap: () {
                Navigator.pop(c);
                _fotoSec(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeriden seç'),
              onTap: () {
                Navigator.pop(c);
                _fotoSec(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Telefonun GPS konumunu alır (özellikle "Buldum" ilanları için).
  Future<void> _konumAl() async {
    setState(() => _konumAliniyor = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _mesaj('Konum servisi kapalı.');
        return;
      }
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        _mesaj('Konum izni verilmedi.');
        return;
      }
      final p = await Geolocator.getCurrentPosition();
      setState(() => _konum = GeoPoint(p.latitude, p.longitude));
      // API ile veri çekme: koordinatı OpenStreetMap'ten adrese çevir
      final adres = await KonumServisi.adresGetir(p.latitude, p.longitude);
      if (mounted) setState(() => _konumAdresi = adres);
    } catch (e) {
      _mesaj('Konum alınamadı.');
    } finally {
      if (mounted) setState(() => _konumAliniyor = false);
    }
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _kaydediliyor = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final ad = await _servis.kullaniciAdi(uid);
      final baslik = _baslikController.text.trim();

      // AKILLI EŞLEŞTİRME: bulunan öğrenci kartındaki numara kayıtlı bir
      // Beykent öğrencisine aitse kartın sahibi otomatik bulunur.
      Ogrenci? kartSahibi;
      String? kartNo;
      if (_kartBulundu) {
        kartNo = _kartNoController.text.trim();
        final bulunan = await _servis.ogrenciNoIleBul(kartNo);
        if (bulunan != null && bulunan.uid != uid) kartSahibi = bulunan;
      }

      final ilanId = await _servis.ilanEkle(Ilan(
        id: '',
        tip: _tip,
        baslik: baslik,
        aciklama: _aciklamaController.text.trim(),
        kategori: _kategori!,
        kampus: _kampus!,
        yer: _yer!,
        sahipId: uid,
        sahipAdi: ad,
        fotoBase64: _fotoBase64,
        konum: _konum,
        konumAdresi: _konumAdresi,
        tarih: DateTime.now(),
        kartNo: kartNo,
        eslesenId: kartSahibi?.uid,
      ));

      if (kartSahibi != null) {
        final sohbetId = await _servis.sohbetBaslat(
          ilanId: ilanId,
          ilanBaslik: baslik,
          aId: uid,
          aAd: ad,
          bId: kartSahibi.uid,
          bAd: kartSahibi.adSoyad,
        );
        await _servis.mesajGonder(
          sohbetId,
          uid,
          'Merhaba ${kartSahibi.adSoyad.split(' ').first}, öğrenci kartını '
          '$_kampus kampüsü, $_yer bölümünde buldum. Nasıl teslim edeyim?',
        );
      }

      if (!mounted) return;
      final sahip = kartSahibi;
      if (sahip != null) {
        await showDialog(
          context: context,
          builder: (c) => AlertDialog(
            icon: const Icon(Icons.verified, color: Colors.green, size: 48),
            title: const Text('Kartın sahibi bulundu!'),
            content: Text(
                'Bu kart ${sahip.adSoyad} (${sahip.bolum}) adlı '
                'Beykent öğrencisine ait. Ona otomatik mesaj gönderildi; '
                'Mesajlar sekmesinden konuşabilirsiniz.'),
            actions: [
              FilledButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('Tamam')),
            ],
          ),
        );
        if (!mounted) return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('İlan yayınlandı')));
    } catch (e) {
      _mesaj('Kaydedilemedi: $e');
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('İlan Ver')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'kayip',
                    label: Text('Kaybettim'),
                    icon: Icon(Icons.report_problem_outlined)),
                ButtonSegment(
                    value: 'bulundu',
                    label: Text('Buldum'),
                    icon: Icon(Icons.inventory_2_outlined)),
              ],
              selected: {_tip},
              onSelectionChanged: (s) => setState(() => _tip = s.first),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _fotoKaynagiSor,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 180,
                  color: renkler.surfaceContainerHighest,
                  child: _fotoBase64 == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                size: 48, color: renkler.primary),
                            const SizedBox(height: 8),
                            const Text('Fotoğraf ekle (isteğe bağlı)'),
                          ],
                        )
                      : Image.memory(base64Decode(_fotoBase64!),
                          fit: BoxFit.cover, width: double.infinity),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final k in kategoriler)
                  DropdownMenuItem(
                    value: k,
                    child: Row(children: [
                      Icon(kategoriIkonu(k), size: 20),
                      const SizedBox(width: 8),
                      Text(k),
                    ]),
                  ),
              ],
              onChanged: (v) => setState(() => _kategori = v),
              validator: (v) => v == null ? 'Kategori seçin' : null,
            ),
            if (_kartBulundu) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: renkler.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.auto_awesome,
                          color: renkler.onTertiaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Akıllı eşleştirme: kartın üzerindeki numarayı yaz, '
                          'sahibini biz bulalım.',
                          style:
                              TextStyle(color: renkler.onTertiaryContainer),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kartNoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Karttaki öğrenci numarası',
                        prefixIcon: Icon(Icons.numbers),
                        filled: true,
                      ),
                      validator: (v) => (_kartBulundu &&
                              (v == null || v.trim().length < 6))
                          ? 'Öğrenci numarasını girin'
                          : null,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _baslikController,
              decoration: const InputDecoration(
                  labelText: 'Başlık', hintText: 'örn. Siyah deri cüzdan'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Başlık girin' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _aciklamaController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
                hintText: 'Rengi, markası, ayırt edici özellikleri...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(_kampus),
                    initialValue: _kampus,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kampüs'),
                    items: [
                      for (final k in kampusler)
                        DropdownMenuItem(value: k, child: Text(k)),
                    ],
                    onChanged: (v) => setState(() => _kampus = v),
                    validator: (v) => v == null ? 'Kampüs seçin' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _yer,
                    isExpanded: true,
                    decoration: InputDecoration(
                        labelText: _tip == 'kayip' ? 'Muhtemel yer' : 'Bulunan yer'),
                    items: [
                      for (final y in kampusYerleri)
                        DropdownMenuItem(value: y, child: Text(y)),
                    ],
                    onChanged: (v) => setState(() => _yer = v),
                    validator: (v) => v == null ? 'Yer seçin' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _konumAliniyor ? null : _konumAl,
              icon: _konumAliniyor
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(_konum == null
                      ? Icons.my_location
                      : Icons.check_circle_outline),
              label: Text(_konum == null
                  ? 'Şu anki konumumu ekle (GPS)'
                  : 'Konum: ${_konumAdresi ?? '${_konum!.latitude.toStringAsFixed(4)}, ${_konum!.longitude.toStringAsFixed(4)}'}'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _kaydediliyor ? null : _kaydet,
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _kaydediliyor
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('İlanı Yayınla'),
            ),
          ],
        ),
      ),
    );
  }
}
