import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_servisi.dart';
import 'sohbet_ekrani.dart';

class MesajlarEkrani extends StatefulWidget {
  const MesajlarEkrani({super.key});

  @override
  State<MesajlarEkrani> createState() => _MesajlarEkraniState();
}

class _MesajlarEkraniState extends State<MesajlarEkrani> {
  final String _benimId = FirebaseAuth.instance.currentUser!.uid;
  late final Stream<List<Map<String, dynamic>>> _akis;

  @override
  void initState() {
    super.initState();
    _akis = FirestoreServisi().sohbetlerim(_benimId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mesajlar')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _akis,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sohbetler = snapshot.data!;
          if (sohbetler.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Henüz mesajın yok.\nBir ilana girip "Mesaj Gönder"e dokunarak sohbet başlatabilirsin.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: sohbetler.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final s = sohbetler[i];
              final katilimcilar = List<String>.from(s['katilimcilar'] ?? []);
              final karsiId = katilimcilar.firstWhere((id) => id != _benimId,
                  orElse: () => _benimId);
              final isimler = Map<String, dynamic>.from(s['isimler'] ?? {});
              final karsiAd = (isimler[karsiId] as String?) ?? 'Kullanıcı';
              final ilanBaslik = (s['ilanBaslik'] as String?) ?? '';
              final sonMesaj = (s['sonMesaj'] as String?) ?? 'Henüz mesaj yok';
              return ListTile(
                leading: CircleAvatar(
                  child: Text(karsiAd.isNotEmpty ? karsiAd[0] : '?'),
                ),
                title: Text(karsiAd),
                subtitle: Text('$ilanBaslik • $sonMesaj',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SohbetEkrani(
                      sohbetId: s['id'],
                      karsiAd: karsiAd,
                      ilanBaslik: ilanBaslik,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
