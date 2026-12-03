import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// OpenStreetMap Nominatim API: GPS koordinatını okunabilir adrese çevirir.
/// Ücretsizdir, API anahtarı gerektirmez.
class KonumServisi {
  static Future<String?> adresGetir(double enlem, double boylam) async {
    final url = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': '$enlem',
      'lon': '$boylam',
      'zoom': '17',
      'accept-language': 'tr',
    });
    try {
      final cevap = await http
          .get(url,
              headers: kIsWeb ? null : {'User-Agent': 'KampusBulur/1.0 (Beykent)'})
          .timeout(const Duration(seconds: 8));
      if (cevap.statusCode != 200) return null;
      final veri = jsonDecode(cevap.body) as Map<String, dynamic>;
      final adres = (veri['address'] as Map?)?.cast<String, dynamic>() ?? {};
      final parcalar = <String>[
        for (final alan in ['road', 'neighbourhood', 'suburb', 'town', 'city_district'])
          if (adres[alan] is String) adres[alan] as String,
      ];
      if (parcalar.isEmpty) return veri['display_name'] as String?;
      return parcalar.take(3).join(', ');
    } catch (_) {
      return null;
    }
  }
}
