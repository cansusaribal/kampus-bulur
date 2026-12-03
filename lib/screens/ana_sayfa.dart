import 'package:flutter/material.dart';

import 'ilan_ekle_ekrani.dart';
import 'ilanlar_ekrani.dart';
import 'mesajlar_ekrani.dart';
import 'profil_ekrani.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _secili = 0;

  final _sayfalar = const [
    IlanlarEkrani(),
    MesajlarEkrani(),
    ProfilEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _secili, children: _sayfalar),
      floatingActionButton: _secili == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IlanEkleEkrani()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('İlan Ver'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _secili,
        onTap: (i) => setState(() => _secili = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.search), label: 'İlanlar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: 'Mesajlar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
