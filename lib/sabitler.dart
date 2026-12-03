import 'package:flutter/material.dart';

/// Beykent laciverti ve vurgu rengi
const Color anaRenk = Color(0xFF0B2C5F);
const Color vurguRenk = Color(0xFFF28C28);

/// Sadece Beykent e-postaları kabul edilir (personel ve öğrenci).
bool beykentEpostasiMi(String eposta) =>
    eposta.trim().toLowerCase().endsWith('beykent.edu.tr');

/// İstanbul Beykent Üniversitesi'nin kampüsleri
const List<String> kampusler = [
  'Ayazağa-Maslak',
  'Taksim',
  'Beylikdüzü',
  'Hadımköy',
];

/// Her kampüste seçilebilecek yerler
const List<String> kampusYerleri = [
  'Kütüphane',
  'Yemekhane',
  'Kantin / Kafeterya',
  'Derslik',
  'Laboratuvar',
  'Spor Salonu',
  'Otopark',
  'Servis Durağı',
  'Bahçe',
  'Giriş / Turnike',
  'Diğer',
];

const String ogrenciKartiKategorisi = 'Öğrenci Kartı';

const List<String> kategoriler = [
  ogrenciKartiKategorisi,
  'Kimlik / Banka Kartı',
  'Telefon',
  'Anahtar',
  'Cüzdan',
  'Çanta',
  'Elektronik',
  'Kıyafet',
  'Kitap / Defter',
  'Diğer',
];

IconData kategoriIkonu(String kategori) {
  switch (kategori) {
    case ogrenciKartiKategorisi:
      return Icons.school_outlined;
    case 'Kimlik / Banka Kartı':
      return Icons.badge_outlined;
    case 'Telefon':
      return Icons.smartphone;
    case 'Anahtar':
      return Icons.key;
    case 'Cüzdan':
      return Icons.account_balance_wallet_outlined;
    case 'Çanta':
      return Icons.backpack_outlined;
    case 'Elektronik':
      return Icons.headphones;
    case 'Kıyafet':
      return Icons.checkroom;
    case 'Kitap / Defter':
      return Icons.menu_book;
    default:
      return Icons.help_outline;
  }
}

/// Öğrenci numarasını gizler: 20211234567 → 2021*****67
String numarayiGizle(String no) {
  if (no.length <= 6) return no;
  return '${no.substring(0, 4)}${'*' * (no.length - 6)}${no.substring(no.length - 2)}';
}

const List<String> _aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

String tarihYaz(DateTime t) => '${t.day} ${_aylar[t.month - 1]} ${t.year}';

String saatYaz(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
