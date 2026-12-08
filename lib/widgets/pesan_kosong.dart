import 'package:flutter/material.dart';

/// Tampilan ikon + pesan di tengah layar untuk daftar kosong atau error.
class PesanKosong extends StatelessWidget {
  final IconData ikon;
  final String pesan;
  const PesanKosong({super.key, required this.ikon, required this.pesan});

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: warna),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center, style: TextStyle(color: warna)),
          ],
        ),
      ),
    );
  }
}
