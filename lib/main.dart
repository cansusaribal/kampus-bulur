import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'sabitler.dart';
import 'screens/ana_sayfa.dart';
import 'screens/giris_ekrani.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase bağlantısı (firebase_options.dart dosyası `flutterfire configure` ile oluşur)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KampusBulurApp());
}

class KampusBulurApp extends StatelessWidget {
  const KampusBulurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Bulur',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: anaRenk),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // Geniş ekranda (Chrome) uygulamayı telefon boyutunda ortalar
      builder: (context, child) {
        final ekran = MediaQuery.of(context);
        if (ekran.size.width <= 500) return child!;
        final yukseklik = min(ekran.size.height - 32, 900.0);
        return ColoredBox(
          color: const Color(0xFFDDE3EE),
          child: Center(
            child: Container(
              width: 412,
              height: yukseklik,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(blurRadius: 30, color: Color(0x33000000)),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: MediaQuery(
                data: ekran.copyWith(size: Size(412, yukseklik)),
                child: child!,
              ),
            ),
          ),
        );
      },
      // Kullanıcı giriş yaptıysa ana sayfa, yapmadıysa giriş ekranı gösterilir
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.hasData ? const AnaSayfa() : const GirisEkrani();
        },
      ),
    );
  }
}
