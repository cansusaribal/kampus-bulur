import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/ilan.dart';
import '../sabitler.dart';
import '../screens/ilan_detay_ekrani.dart';

/// İlanın fotoğrafını (yoksa kategori ikonunu) gösterir.
class IlanFoto extends StatelessWidget {
  final Ilan ilan;
  final double boyut;
  const IlanFoto({super.key, required this.ilan, this.boyut = 72});

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    if (ilan.fotoBase64 != null && ilan.fotoBase64!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          base64Decode(ilan.fotoBase64!),
          width: boyut,
          height: boyut,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        color: renkler.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(kategoriIkonu(ilan.kategori),
          color: renkler.onPrimaryContainer, size: boyut * 0.45),
    );
  }
}

/// Listede görünen ilan kartı.
class IlanKarti extends StatelessWidget {
  final Ilan ilan;
  const IlanKarti({super.key, required this.ilan});

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => IlanDetayEkrani(ilan: ilan)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IlanFoto(ilan: ilan),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ilan.baslik,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.place_outlined,
                            size: 16, color: renkler.outline),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            '${ilan.kampus.isEmpty ? '' : '${ilan.kampus} · '}${ilan.yer} • ${tarihYaz(ilan.tarih)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: renkler.outline),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        _Etiket(
                          metin: ilan.kategori,
                          arkaPlan: renkler.secondaryContainer,
                          yazi: renkler.onSecondaryContainer,
                        ),
                        if (ilan.teslimEdildi)
                          _Etiket(
                            metin: 'Teslim edildi',
                            arkaPlan: renkler.tertiaryContainer,
                            yazi: renkler.onTertiaryContainer,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiket extends StatelessWidget {
  final String metin;
  final Color arkaPlan;
  final Color yazi;
  const _Etiket(
      {required this.metin, required this.arkaPlan, required this.yazi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: arkaPlan,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(metin, style: TextStyle(color: yazi, fontSize: 12)),
    );
  }
}
