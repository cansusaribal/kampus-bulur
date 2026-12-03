import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../sabitler.dart';
import '../services/firestore_servisi.dart';

class SohbetEkrani extends StatefulWidget {
  final String sohbetId;
  final String karsiAd;
  final String ilanBaslik;
  const SohbetEkrani({
    super.key,
    required this.sohbetId,
    required this.karsiAd,
    required this.ilanBaslik,
  });

  @override
  State<SohbetEkrani> createState() => _SohbetEkraniState();
}

class _SohbetEkraniState extends State<SohbetEkrani> {
  final _servis = FirestoreServisi();
  final _mesajController = TextEditingController();
  final String _benimId = FirebaseAuth.instance.currentUser!.uid;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _akis;

  @override
  void initState() {
    super.initState();
    _akis = _servis.mesajlar(widget.sohbetId);
  }

  @override
  void dispose() {
    _mesajController.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    final metin = _mesajController.text.trim();
    if (metin.isEmpty) return;
    _mesajController.clear();
    await _servis.mesajGonder(widget.sohbetId, _benimId, metin);
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.karsiAd),
            Text(widget.ilanBaslik,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _akis,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Hata: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final mesajlar = snapshot.data!.docs.reversed.toList();
                if (mesajlar.isEmpty) {
                  return const Center(child: Text('İlk mesajı sen gönder 👋'));
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: mesajlar.length,
                  itemBuilder: (context, i) {
                    final m = mesajlar[i].data();
                    final benim = m['gonderenId'] == _benimId;
                    final zaman = (m['zaman'] as Timestamp?)?.toDate();
                    return Align(
                      alignment:
                          benim ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: benim
                              ? renkler.primary
                              : renkler.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              m['metin'] ?? '',
                              style: TextStyle(
                                  color: benim
                                      ? renkler.onPrimary
                                      : renkler.onSurface),
                            ),
                            if (zaman != null)
                              Text(
                                saatYaz(zaman),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: benim
                                      ? renkler.onPrimary
                                      : renkler.outline,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mesajController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Mesaj yaz...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _gonder(),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _gonder,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
