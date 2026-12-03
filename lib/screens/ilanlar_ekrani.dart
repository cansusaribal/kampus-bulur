import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/ilan.dart';
import '../sabitler.dart';
import '../services/firestore_servisi.dart';
import '../widgets/ilan_karti.dart';
import 'ilan_detay_ekrani.dart';

/// Ana sayfa: Kayıp / Bulunan sekmeleri, kampüs, arama ve kategori filtresi.
class IlanlarEkrani extends StatefulWidget {
  const IlanlarEkrani({super.key});

  @override
  State<IlanlarEkrani> createState() => _IlanlarEkraniState();
}

class _IlanlarEkraniState extends State<IlanlarEkrani> {
  String _arama = '';
  String? _kategori; // null = Tümü
  String? _kampus; // null = Tüm kampüsler
  late final Stream<List<Ilan>> _banaAitKartlar;

  @override
  void initState() {
    super.initState();
    _banaAitKartlar = FirestoreServisi()
        .banaAitBulunanKartlar(FirebaseAuth.instance.currentUser!.uid);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: anaRenk,
          foregroundColor: Colors.white,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kampüs Bulur',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(_kampus == null ? 'Tüm kampüsler' : '$_kampus Kampüsü',
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Kampüs seç',
              icon: const Icon(Icons.location_city),
              onSelected: (v) =>
                  setState(() => _kampus = v == 'tum' ? null : v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'tum', child: Text('Tüm kampüsler')),
                for (final k in kampusler)
                  PopupMenuItem(value: k, child: Text(k)),
              ],
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: vurguRenk,
            tabs: [
              Tab(icon: Icon(Icons.report_problem_outlined), text: 'Kayıp'),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Bulunan'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Öğrenci numarasıyla eşleşen kart varsa üstte uyarı gösterilir
            StreamBuilder<List<Ilan>>(
              stream: _banaAitKartlar,
              builder: (context, snapshot) {
                final kartlar = snapshot.data ?? [];
                if (kartlar.isEmpty) return const SizedBox.shrink();
                final ilan = kartlar.first;
                return Card(
                  color: const Color(0xFFE6F4EA),
                  margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: ListTile(
                    leading: const Icon(Icons.verified,
                        color: Color(0xFF1E7B34), size: 32),
                    title: const Text('Öğrenci kartın bulundu!',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${ilan.sahipAdi} kartını ${ilan.kampus} · ${ilan.yer} bölümünde buldu.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => IlanDetayEkrani(ilan: ilan)),
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Eşya ara (örn. cüzdan, anahtar)',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _arama = v.trim()),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: const Text('Tümü'),
                      selected: _kategori == null,
                      onSelected: (_) => setState(() => _kategori = null),
                    ),
                  ),
                  for (final k in kategoriler)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(k),
                        selected: _kategori == k,
                        onSelected: (_) => setState(() => _kategori = k),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  IlanListesi(
                      tip: 'kayip',
                      arama: _arama,
                      kategori: _kategori,
                      kampus: _kampus),
                  IlanListesi(
                      tip: 'bulundu',
                      arama: _arama,
                      kategori: _kategori,
                      kampus: _kampus),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IlanListesi extends StatefulWidget {
  final String tip;
  final String arama;
  final String? kategori;
  final String? kampus;
  const IlanListesi({
    super.key,
    required this.tip,
    required this.arama,
    this.kategori,
    this.kampus,
  });

  @override
  State<IlanListesi> createState() => _IlanListesiState();
}

class _IlanListesiState extends State<IlanListesi> {
  late final Stream<List<Ilan>> _akis;

  @override
  void initState() {
    super.initState();
    _akis = FirestoreServisi().ilanlariGetir(widget.tip);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Ilan>>(
      stream: _akis,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final aranan = widget.arama.toLowerCase();
        final ilanlar = snapshot.data!.where((i) {
          if (i.teslimEdildi) return false;
          if (widget.kampus != null && i.kampus != widget.kampus) return false;
          if (widget.kategori != null && i.kategori != widget.kategori) {
            return false;
          }
          if (aranan.isEmpty) return true;
          return i.baslik.toLowerCase().contains(aranan) ||
              i.aciklama.toLowerCase().contains(aranan) ||
              i.yer.toLowerCase().contains(aranan);
        }).toList();

        if (ilanlar.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off,
                    size: 56, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 8),
                const Text('Bu filtrede ilan yok'),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 90),
          itemCount: ilanlar.length,
          itemBuilder: (_, i) => IlanKarti(ilan: ilanlar[i]),
        );
      },
    );
  }
}
