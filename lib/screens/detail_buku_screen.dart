import 'package:flutter/material.dart';

import '../models/buku.dart';
import '../models/favorit.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../utils/aturan.dart';
import '../utils/format.dart';
import '../widgets/dialog.dart';
import '../widgets/pesan_kosong.dart';
import '../widgets/sampul_buku.dart';
import '../widgets/status_chip.dart';

/// WR-Detail Buku. REQ-F-2.5, 3.1 s.d. 3.5, 3.9 s.d. 3.11
class DetailBukuScreen extends StatefulWidget {
  final String uid;
  final String bukuId;
  const DetailBukuScreen({super.key, required this.uid, required this.bukuId});

  @override
  State<DetailBukuScreen> createState() => _DetailBukuScreenState();
}

class _DetailBukuScreenState extends State<DetailBukuScreen> {
  late final Stream<Buku?> _streamBuku =
      DataService.instance.streamBukuById(widget.bukuId);
  late final Stream<List<Favorit>> _streamFavorit =
      DataService.instance.streamFavorit(widget.uid);
  bool _memuat = false;

  Future<void> _booking(Buku buku) async {
    setState(() => _memuat = true);
    try {
      final batasAmbil = await DataService.instance.buatBooking(uid: widget.uid, buku: buku);
      if (!mounted) return;
      await tampilkanInfo(
        context,
        ikon: Icons.check_circle_outline,
        judul: 'Booking berhasil',
        pesan: 'Silakan ambil buku "${buku.judul}" di perpustakaan sebelum '
            '${formatTanggalJam(batasAmbil)}.\n\n'
            'Masa peminjaman ${Aturan.masaPinjam.inDays} hari dihitung sejak buku diambil. '
            'Keterlambatan pengembalian dikenai suspend akun selama '
            '${Aturan.masaSuspend.inDays} hari.',
      );
    } on PesanException catch (e) {
      if (mounted) {
        await tampilkanInfo(context,
            ikon: Icons.block, judul: 'Booking ditolak', pesan: e.pesan);
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _ubahFavorit(bool sekarangFavorit) async {
    try {
      await DataService.instance.ubahFavorit(
        uid: widget.uid,
        bukuId: widget.bukuId,
        jadikanFavorit: !sekarangFavorit,
      );
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Buku?>(
      stream: _streamBuku,
      builder: (context, snap) {
        final buku = snap.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Buku'),
            actions: [
              StreamBuilder<List<Favorit>>(
                stream: _streamFavorit,
                builder: (context, snapFav) {
                  final favorit = (snapFav.data ?? const <Favorit>[])
                      .any((f) => f.bukuId == widget.bukuId);
                  return IconButton(
                    tooltip: favorit ? 'Hapus dari favorit' : 'Tambah ke favorit',
                    onPressed: () => _ubahFavorit(favorit),
                    icon: Icon(
                      favorit ? Icons.favorite : Icons.favorite_border,
                      color: favorit ? Colors.red : null,
                    ),
                  );
                },
              ),
            ],
          ),
          body: _isi(snap),
          bottomNavigationBar: buku == null ? null : _tombolBooking(buku),
        );
      },
    );
  }

  Widget _isi(AsyncSnapshot<Buku?> snap) {
    if (snap.hasError) {
      return PesanKosong(
          ikon: Icons.error_outline, pesan: AuthService.pesanError(snap.error!));
    }
    if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    final buku = snap.data;
    if (buku == null) {
      return const PesanKosong(ikon: Icons.search_off, pesan: 'Buku tidak ditemukan');
    }
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: SampulBuku(url: buku.coverUrl, lebar: 140, tinggi: 200)),
        const SizedBox(height: 16),
        Text(buku.judul, textAlign: TextAlign.center, style: teks.headlineSmall),
        const SizedBox(height: 4),
        Text(buku.penulis,
            textAlign: TextAlign.center,
            style: teks.titleMedium?.copyWith(color: skema.onSurfaceVariant)),
        const SizedBox(height: 12),
        Center(child: StatusChip.buku(buku.getStatus())),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                _baris('Penerbit', buku.penerbit),
                _baris('Tahun terbit', buku.tahunTerbit == 0 ? '-' : '${buku.tahunTerbit}'),
                _baris('Kategori', buku.kategori),
                _baris('Stok tersedia', '${buku.stokTersedia} dari ${buku.stokTotal}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Sinopsis', style: teks.titleMedium),
        const SizedBox(height: 6),
        Text(buku.sinopsis.isEmpty ? '-' : buku.sinopsis,
            style: teks.bodyMedium, textAlign: TextAlign.justify),
      ],
    );
  }

  Widget _baris(String label, String nilai) {
    final skema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: skema.onSurfaceVariant)),
          ),
          Expanded(child: Text(nilai.isEmpty ? '-' : nilai)),
        ],
      ),
    );
  }

  /// REQ-F-3.1: tombol Booking hanya tampil bila stok tersedia > 0.
  Widget _tombolBooking(Buku buku) {
    final skema = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: buku.stokTersedia > 0
            ? FilledButton.icon(
                onPressed: _memuat ? null : () => _booking(buku),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: _memuat
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.bookmark_add_outlined),
                label: const Text('Booking'),
              )
            : Text(
                'Stok buku sedang habis. Silakan cek kembali nanti.',
                textAlign: TextAlign.center,
                style: TextStyle(color: skema.onSurfaceVariant),
              ),
      ),
    );
  }
}
