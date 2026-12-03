import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../sabitler.dart';
import '../services/firestore_servisi.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _adController = TextEditingController();
  final _noController = TextEditingController();
  final _bolumController = TextEditingController();
  final _epostaController = TextEditingController();
  final _sifreController = TextEditingController();
  String? _kampus;
  bool _kayitModu = false;
  bool _yukleniyor = false;

  @override
  void dispose() {
    _adController.dispose();
    _noController.dispose();
    _bolumController.dispose();
    _epostaController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  String _hataMesaji(String kod) {
    switch (kod) {
      case 'invalid-email':
        return 'E-posta adresi geçersiz.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-posta veya şifre hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta ile zaten bir hesap var.';
      case 'weak-password':
        return 'Şifre en az 6 karakter olmalı.';
      case 'network-request-failed':
        return 'İnternet bağlantısını kontrol edin.';
      default:
        return 'Bir hata oluştu ($kod).';
    }
  }

  Future<void> _gonder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _yukleniyor = true);
    final auth = FirebaseAuth.instance;
    final eposta = _epostaController.text.trim().toLowerCase();
    final sifre = _sifreController.text;
    try {
      if (_kayitModu) {
        final sonuc = await auth.createUserWithEmailAndPassword(
            email: eposta, password: sifre);
        final kullanici = sonuc.user!;
        final ad = _adController.text.trim();
        await kullanici.updateDisplayName(ad);
        await FirestoreServisi().ogrenciKaydet(
          uid: kullanici.uid,
          adSoyad: ad,
          eposta: eposta,
          ogrenciNo: _noController.text.trim(),
          bolum: _bolumController.text.trim(),
          kampus: _kampus!,
        );
        // Beykent e-postasına doğrulama bağlantısı gönderilir
        try {
          await kullanici.sendEmailVerification();
        } catch (_) {}
      } else {
        await auth.signInWithEmailAndPassword(email: eposta, password: sifre);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_hataMesaji(e.code))));
      }
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.symmetric(horizontal: 120),
                      decoration: BoxDecoration(
                        color: anaRenk,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Icon(Icons.travel_explore,
                          size: 56, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Kampüs Bulur',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                              fontWeight: FontWeight.bold, color: anaRenk),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Beykent Üniversitesi Kayıp Eşya Platformu',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: renkler.outline),
                    ),
                    const SizedBox(height: 28),
                    if (_kayitModu) ...[
                      TextFormField(
                        controller: _adController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Ad Soyad',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Ad soyad girin'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Öğrenci Numarası',
                          prefixIcon: Icon(Icons.numbers),
                          helperText:
                              'Kartın bulunursa sana otomatik haber verilir',
                        ),
                        validator: (v) {
                          final no = v?.trim() ?? '';
                          if (no.length < 6 || int.tryParse(no) == null) {
                            return 'Geçerli bir öğrenci numarası girin';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bolumController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Bölüm',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Bölüm girin'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _kampus,
                        decoration: const InputDecoration(
                          labelText: 'Kampüs',
                          prefixIcon: Icon(Icons.location_city),
                        ),
                        items: [
                          for (final k in kampusler)
                            DropdownMenuItem(value: k, child: Text(k)),
                        ],
                        onChanged: (v) => setState(() => _kampus = v),
                        validator: (v) => v == null ? 'Kampüs seçin' : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _epostaController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Beykent e-postası',
                        hintText: 'ad.soyad@ogr.beykent.edu.tr',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || !v.contains('@')) {
                          return 'Geçerli bir e-posta girin';
                        }
                        if (!beykentEpostasiMi(v)) {
                          return 'Sadece Beykent e-postası (…beykent.edu.tr) kabul edilir';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _sifreController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Şifre',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Şifre en az 6 karakter olmalı'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _yukleniyor ? null : _gonder,
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: _yukleniyor
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_kayitModu ? 'Kayıt Ol' : 'Giriş Yap'),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _kayitModu = !_kayitModu),
                      child: Text(_kayitModu
                          ? 'Zaten hesabın var mı? Giriş yap'
                          : 'Hesabın yok mu? Beykent e-postanla kayıt ol'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
