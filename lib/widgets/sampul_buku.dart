import 'package:flutter/material.dart';

/// Menampilkan sampul buku dari URL; bila kosong/gagal dimuat,
/// menampilkan ikon buku sebagai pengganti.
class SampulBuku extends StatelessWidget {
  final String url;
  final double lebar;
  final double tinggi;

  const SampulBuku({
    super.key,
    required this.url,
    this.lebar = 60,
    this.tinggi = 85,
  });

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final pengganti = Container(
      width: lebar,
      height: tinggi,
      color: skema.primaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.menu_book_rounded,
          color: skema.onPrimaryContainer, size: lebar * 0.5),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url.isEmpty
          ? pengganti
          : Image.network(
              url,
              width: lebar,
              height: tinggi,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => pengganti,
              loadingBuilder: (ctx, child, progress) =>
                  progress == null ? child : pengganti,
            ),
    );
  }
}
