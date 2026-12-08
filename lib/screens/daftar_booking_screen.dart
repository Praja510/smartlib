import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../utils/aturan.dart';
import '../utils/format.dart';
import '../widgets/dialog.dart';
import '../widgets/pesan_kosong.dart';
import '../widgets/status_chip.dart';

/// WR-Daftar Booking. REQ-F-3.6, 3.7, 3.9 s.d. 3.11
class DaftarBookingScreen extends StatefulWidget {
  final String uid;
  const DaftarBookingScreen({super.key, required this.uid});

  @override
  State<DaftarBookingScreen> createState() => _DaftarBookingScreenState();
}

class _DaftarBookingScreenState extends State<DaftarBookingScreen> {
  late final Stream<List<Booking>> _stream = DataService.instance.streamBooking(widget.uid);
  final Set<String> _sedangDibatalkan = {};

  Future<void> _batalkan(Booking b) async {
    final yakin = await tampilkanKonfirmasi(
      context,
      judul: 'Batalkan booking',
      pesan: 'Batalkan booking "${b.judulBuku}"? Stok buku akan dikembalikan.',
      teksYa: 'Batalkan',
      teksBatal: 'Tidak',
      berbahaya: true,
    );
    if (!yakin || !mounted) return;
    setState(() => _sedangDibatalkan.add(b.id));
    try {
      await DataService.instance.batalkanBooking(b);
      if (mounted) tampilkanPesan(context, 'Booking dibatalkan');
    } on PesanException catch (e) {
      if (mounted) tampilkanPesan(context, e.pesan, gagal: true);
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    } finally {
      if (mounted) setState(() => _sedangDibatalkan.remove(b.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Booking')),
      body: StreamBuilder<List<Booking>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return PesanKosong(
                ikon: Icons.error_outline, pesan: AuthService.pesanError(snap.error!));
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final daftar = snap.data!;
          final sekarang = DateTime.now();
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _Ringkasan(daftar: daftar, sekarang: sekarang),
              if (daftar.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: PesanKosong(
                    ikon: Icons.bookmark_border,
                    pesan: 'Belum ada booking.\nPilih buku di Beranda lalu tekan Booking.',
                  ),
                ),
              for (final b in daftar)
                _KartuBooking(
                  booking: b,
                  sekarang: sekarang,
                  memuat: _sedangDibatalkan.contains(b.id),
                  onBatalkan: () => _batalkan(b),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Ringkasan kuota 3 buku, status suspend, dan keterlambatan.
class _Ringkasan extends StatelessWidget {
  final List<Booking> daftar;
  final DateTime sekarang;
  const _Ringkasan({required this.daftar, required this.sekarang});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final dipegang = AturanBooking.jumlahDipegang(daftar, sekarang);
    final akhirSuspend = AturanBooking.suspendSampai(daftar);
    final suspend = akhirSuspend != null && sekarang.isBefore(akhirSuspend);
    final terlambat = daftar.where((b) => b.terlambatKembali(sekarang)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: ListTile(
            leading: const Icon(Icons.library_books_outlined),
            title: Text('Buku dipegang: $dipegang dari ${Aturan.maksBuku}'),
            subtitle: const Text('Termasuk booking aktif dan buku yang sedang dipinjam'),
          ),
        ),
        if (suspend)
          _Peringatan(
            warna: skema.errorContainer,
            warnaTeks: skema.onErrorContainer,
            ikon: Icons.block,
            teks: 'Akun Anda sedang di-suspend karena terlambat mengembalikan buku. '
                'Booking dapat dilakukan kembali setelah ${formatTanggalJam(akhirSuspend)}.',
          ),
        for (final b in terlambat)
          _Peringatan(
            warna: skema.errorContainer,
            warnaTeks: skema.onErrorContainer,
            ikon: Icons.warning_amber_rounded,
            teks: '"${b.judulBuku}" melewati batas pengembalian '
                '(${formatTanggalJam(b.batasKembali!)}). Segera kembalikan buku. '
                'Keterlambatan dikenai suspend ${Aturan.masaSuspend.inDays} hari.',
          ),
      ],
    );
  }
}

class _Peringatan extends StatelessWidget {
  final Color warna;
  final Color warnaTeks;
  final IconData ikon;
  final String teks;
  const _Peringatan({
    required this.warna,
    required this.warnaTeks,
    required this.ikon,
    required this.teks,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: warna,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warnaTeks),
            const SizedBox(width: 12),
            Expanded(child: Text(teks, style: TextStyle(color: warnaTeks))),
          ],
        ),
      ),
    );
  }
}

class _KartuBooking extends StatelessWidget {
  final Booking booking;
  final DateTime sekarang;
  final bool memuat;
  final VoidCallback onBatalkan;

  const _KartuBooking({
    required this.booking,
    required this.sekarang,
    required this.memuat,
    required this.onBatalkan,
  });

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    final lewatBatasAmbil = b.sudahLewatBatasAmbil(sekarang);
    final bisaDibatalkan = b.status == StatusBooking.aktif && !lewatBatasAmbil;

    final info = <String>['Dibooking: ${formatTanggalJam(b.waktuBooking)}'];
    switch (b.status) {
      case StatusBooking.aktif:
        info.add(lewatBatasAmbil
            ? 'Batas ambil terlewati (${formatTanggalJam(b.batasAmbil)})'
            : 'Ambil sebelum: ${formatTanggalJam(b.batasAmbil)}');
      case StatusBooking.diambil:
        if (b.waktuAmbil != null) info.add('Diambil: ${formatTanggalJam(b.waktuAmbil!)}');
        if (b.batasKembali != null) {
          info.add('Kembalikan sebelum: ${formatTanggalJam(b.batasKembali!)}');
        }
      case StatusBooking.dikembalikan:
        if (b.waktuKembali != null) {
          info.add('Dikembalikan: ${formatTanggalJam(b.waktuKembali!)}'
              '${b.dikembalikanTerlambat() ? ' (terlambat)' : ''}');
        }
      case StatusBooking.dibatalkan:
      case StatusBooking.kedaluwarsa:
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    b.judulBuku.isEmpty ? 'Buku' : b.judulBuku,
                    style: teks.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip.booking(b.status),
              ],
            ),
            const SizedBox(height: 8),
            for (final baris in info)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  baris,
                  style: teks.bodyMedium?.copyWith(
                    color: (b.terlambatKembali(sekarang) && baris.startsWith('Kembalikan')) ||
                            baris.startsWith('Batas ambil terlewati')
                        ? skema.error
                        : skema.onSurfaceVariant,
                  ),
                ),
              ),
            if (bisaDibatalkan) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: memuat ? null : onBatalkan,
                  icon: memuat
                      ? const SizedBox(
                          width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.close),
                  label: const Text('Batalkan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
