import 'package:flutter/material.dart';

import '../models/buku.dart';
import 'sampul_buku.dart';
import 'status_chip.dart';

/// Kartu buku pada Beranda dan Buku Favorit.
class KartuBuku extends StatelessWidget {
  final Buku buku;
  final bool favorit;
  final VoidCallback onTap;
  final VoidCallback onFavorit;

  /// Ikon tombol favorit (default: hati). Di layar Favorit diganti ikon hapus.
  final IconData? ikonAksi;
  final String? tooltipAksi;

  const KartuBuku({
    super.key,
    required this.buku,
    required this.favorit,
    required this.onTap,
    required this.onFavorit,
    this.ikonAksi,
    this.tooltipAksi,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SampulBuku(url: buku.coverUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(buku.judul,
                        style: teks.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(buku.penulis,
                        style: teks.bodyMedium?.copyWith(color: skema.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(buku.kategori,
                        style: teks.bodySmall?.copyWith(color: skema.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    StatusChip.buku(buku.getStatus()),
                  ],
                ),
              ),
              IconButton(
                tooltip: tooltipAksi ?? (favorit ? 'Hapus dari favorit' : 'Tambah ke favorit'),
                onPressed: onFavorit,
                icon: Icon(
                  ikonAksi ?? (favorit ? Icons.favorite : Icons.favorite_border),
                  color: ikonAksi != null ? skema.error : (favorit ? Colors.red : null),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
