import 'package:flutter/material.dart';

import '../utils/aturan.dart';

/// WR-Bantuan: pertanyaan umum dan langkah singkat pemesanan buku.
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  static final _faq = <(String, String)>[
    (
      'Bagaimana cara booking buku?',
      '1. Cari buku di Beranda.\n'
          '2. Buka Detail Buku lalu tekan tombol Booking.\n'
          '3. Ambil buku di perpustakaan sebelum batas waktu yang ditampilkan.\n'
          '4. Petugas akan mengubah status booking Anda menjadi Diambil.',
    ),
    (
      'Berapa lama batas pengambilan buku?',
      'Buku harus diambil dalam ${Aturan.batasAmbil.inHours} jam sejak booking. '
          'Jika tidak diambil, booking otomatis menjadi Kedaluwarsa dan stok dikembalikan.',
    ),
    (
      'Berapa banyak buku yang boleh dipinjam?',
      'Maksimal ${Aturan.maksBuku} buku pada saat yang sama, termasuk booking yang masih aktif. '
          'Jika batas tercapai, kembalikan buku terlebih dahulu sebelum meminjam kembali.',
    ),
    (
      'Berapa lama masa peminjaman?',
      '${Aturan.masaPinjam.inDays} hari (1 minggu) terhitung sejak tanggal buku diambil '
          'di perpustakaan. Tanggal batas pengembalian dapat dilihat di menu Booking.',
    ),
    (
      'Apa sanksi jika terlambat mengembalikan buku?',
      'Akun Anda ditangguhkan (suspend) selama ${Aturan.masaSuspend.inDays} hari sejak buku '
          'dikembalikan. Selama masa suspend, Anda tidak dapat melakukan booking.',
    ),
    (
      'Bagaimana cara membatalkan booking?',
      'Buka menu Booking, lalu tekan Batalkan pada booking yang masih berstatus Aktif.',
    ),
    (
      'Apa arti status buku?',
      'Tersedia: stok masih ada.\n'
          'Dipesan: seluruh stok sedang dibooking pengguna lain.\n'
          'Dipinjam: seluruh stok sedang dipinjam.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bantuan')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final (tanya, jawab) in _faq)
            ExpansionTile(
              title: Text(tanya),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(jawab)],
            ),
        ],
      ),
    );
  }
}
