import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/ilan.dart';
import '../sabitler.dart';
import '../services/firestore_servisi.dart';
import 'sohbet_ekrani.dart';

class IlanDetayEkrani extends StatefulWidget {
  final Ilan ilan;
  const IlanDetayEkrani({super.key, required this.ilan});

  @override
  State<IlanDetayEkrani> createState() => _IlanDetayEkraniState();
}

class _IlanDetayEkraniState extends State<IlanDetayEkrani> {
  final _servis = FirestoreServisi();
  bool _islemde = false;

  Ilan get ilan => widget.ilan;
  String get _benimId => FirebaseAuth.instance.currentUser!.uid;
  bool get _benimIlanim => ilan.sahipId == _benimId;

  Future<void> _haritadaAc() async {
    final k = ilan.konum!;
    final url = Uri.parse(
        'https://www.openstreetmap.org/?mlat=${k.latitude}&mlon=${k.longitude}#map=18/${k.latitude}/${k.longitude}');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _mesajGonder() async {
    setState(() => _islemde = true);
    try {
      final benimAdim = await _servis.kullaniciAdi(_benimId);
      final sohbetId = await _servis.sohbetBaslat(
        ilanId: ilan.id,
        ilanBaslik: ilan.baslik,
        aId: _benimId,
        aAd: benimAdim,
        bId: ilan.sahipId,
        bAd: ilan.sahipAdi,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SohbetEkrani(
            sohbetId: sohbetId,
            karsiAd: ilan.sahipAdi,
            ilanBaslik: ilan.baslik,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _islemde = false);
    }
  }

  Future<void> _teslimEdildi() async {
    setState(() => _islemde = true);
    await _servis.teslimEdildiIsaretle(ilan.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İlan teslim edildi olarak işaretlendi')));
    Navigator.pop(context);
  }

  Future<void> _sil() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('İlanı sil'),
        content: const Text('Bu ilan kalıcı olarak silinecek. Emin misin?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (onay != true) return;
    await _servis.ilanSil(ilan.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(ilan.kayipMi ? 'Kayıp İlanı' : 'Bulunan Eşya'),
        actions: [
          if (_benimIlanim)
            IconButton(
                onPressed: _sil, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: (ilan.fotoBase64 != null && ilan.fotoBase64!.isNotEmpty)
                  ? Image.memory(base64Decode(ilan.fotoBase64!),
                      fit: BoxFit.cover)
                  : Container(
                      color: renkler.primaryContainer,
                      child: Icon(kategoriIkonu(ilan.kategori),
                          size: 96, color: renkler.onPrimaryContainer),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Chip(
                label: Text(ilan.kayipMi ? 'KAYIP' : 'BULUNDU'),
                backgroundColor: ilan.kayipMi
                    ? renkler.errorContainer
                    : renkler.primaryContainer,
              ),
              const SizedBox(width: 8),
              if (ilan.teslimEdildi) const Chip(label: Text('Teslim edildi')),
            ],
          ),
          if (ilan.eslesenId == _benimId)
            Card(
              color: const Color(0xFFE6F4EA),
              child: const ListTile(
                leading: Icon(Icons.verified, color: Color(0xFF1E7B34)),
                title: Text('Bu kart sana ait!'),
                subtitle: Text(
                    'Öğrenci numaran eşleşti. Bulan kişiye mesaj gönderip kartını teslim al.'),
              ),
            ),
          const SizedBox(height: 8),
          Text(ilan.baslik,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (ilan.aciklama.isNotEmpty)
            Text(ilan.aciklama, style: Theme.of(context).textTheme.bodyLarge),
          const Divider(height: 32),
          _BilgiSatiri(
              ikon: kategoriIkonu(ilan.kategori),
              baslik: 'Kategori',
              deger: ilan.kategori),
          _BilgiSatiri(
              ikon: Icons.place_outlined,
              baslik: 'Yer',
              deger: ilan.kampus.isEmpty
                  ? ilan.yer
                  : '${ilan.kampus} Kampüsü · ${ilan.yer}'),
          if (ilan.kartNo != null && ilan.kartNo!.isNotEmpty)
            _BilgiSatiri(
                ikon: Icons.numbers,
                baslik: 'Karttaki öğrenci no (gizlilik için kısmen gizli)',
                deger: numarayiGizle(ilan.kartNo!)),
          _BilgiSatiri(
              ikon: Icons.calendar_today_outlined,
              baslik: 'Tarih',
              deger: tarihYaz(ilan.tarih)),
          _BilgiSatiri(
              ikon: Icons.person_outline,
              baslik: 'İlan sahibi',
              deger: ilan.sahipAdi),
          if (ilan.konumAdresi != null)
            _BilgiSatiri(
                ikon: Icons.map_outlined,
                baslik: 'GPS adresi (OpenStreetMap)',
                deger: ilan.konumAdresi!),
          if (ilan.konum != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _haritadaAc,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Konumu Haritada Göster'),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _benimIlanim
              ? (ilan.teslimEdildi
                  ? const SizedBox.shrink()
                  : FilledButton.icon(
                      onPressed: _islemde ? null : _teslimEdildi,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Teslim Edildi Olarak İşaretle'),
                    ))
              : FilledButton.icon(
                  onPressed: _islemde ? null : _mesajGonder,
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('İlan Sahibine Mesaj Gönder'),
                ),
        ),
      ),
    );
  }
}

class _BilgiSatiri extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String deger;
  const _BilgiSatiri(
      {required this.ikon, required this.baslik, required this.deger});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ikon),
      title: Text(baslik),
      subtitle: Text(deger),
    );
  }
}
