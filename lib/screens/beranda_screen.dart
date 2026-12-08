import 'package:flutter/material.dart';

import '../models/buku.dart';
import '../models/favorit.dart';
import '../models/pengguna.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/dialog.dart';
import '../widgets/kartu_buku.dart';
import '../widgets/pesan_kosong.dart';
import 'detail_buku_screen.dart';

/// WR-Beranda: sapaan, pencarian, kategori, dan daftar buku.
/// REQ-F-1.6, 2.1 s.d. 2.4, 2.6, 2.7
class BerandaScreen extends StatefulWidget {
  final String uid;
  const BerandaScreen({super.key, required this.uid});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  static const _semua = 'Semua';
  final _cari = TextEditingController();
  String _kategori = _semua;

  late final Stream<List<Buku>> _streamBuku = DataService.instance.streamBuku();
  late final Stream<List<Favorit>> _streamFavorit =
      DataService.instance.streamFavorit(widget.uid);
  late final Stream<Pengguna?> _streamPengguna =
      DataService.instance.streamPengguna(widget.uid);

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _ubahFavorit(Buku buku, bool sekarangFavorit) async {
    try {
      await DataService.instance.ubahFavorit(
        uid: widget.uid,
        bukuId: buku.id,
        jadikanFavorit: !sekarangFavorit,
      );
      if (mounted) {
        tampilkanPesan(
            context, sekarangFavorit ? 'Dihapus dari favorit' : 'Ditambahkan ke favorit');
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SmartLib')),
      // Stream favorit dipasang paling luar agar selalu aktif.
      body: StreamBuilder<List<Favorit>>(
        stream: _streamFavorit,
        builder: (context, snapFav) {
          final idFavorit =
              (snapFav.data ?? const <Favorit>[]).map((f) => f.bukuId).toSet();
          return StreamBuilder<List<Buku>>(
            stream: _streamBuku,
            builder: (context, snapBuku) => _isi(snapBuku, idFavorit),
          );
        },
      ),
    );
  }

  Widget _isi(AsyncSnapshot<List<Buku>> snapBuku, Set<String> idFavorit) {
    final semuaBuku = snapBuku.data ?? const <Buku>[];
    final kategori = <String>{
      _semua,
      ...semuaBuku.map((b) => b.kategori).where((k) => k.isNotEmpty),
    }.toList();

    // REQ-F-2.3 dan 2.4: pencarian dan penyaringan kategori.
    final hasil = semuaBuku
        .where((b) => _kategori == _semua || b.kategori == _kategori)
        .where((b) => b.cocokDengan(_cari.text))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: StreamBuilder<Pengguna?>(
            stream: _streamPengguna,
            builder: (context, snap) {
              final nama = snap.data?.namaLengkap ??
                  AuthService.instance.penggunaSaatIni?.displayName ??
                  '';
              return Text(
                nama.isEmpty ? 'Halo!' : 'Halo, $nama!',
                style: Theme.of(context).textTheme.titleLarge,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _cari,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari judul atau penulis',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _cari.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(_cari.clear),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: kategori.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => ChoiceChip(
              label: Text(kategori[i]),
              selected: _kategori == kategori[i],
              onSelected: (_) => setState(() => _kategori = kategori[i]),
            ),
          ),
        ),
        Expanded(child: _daftarBuku(snapBuku, hasil, idFavorit)),
      ],
    );
  }

  Widget _daftarBuku(
    AsyncSnapshot<List<Buku>> snapBuku,
    List<Buku> hasil,
    Set<String> idFavorit,
  ) {
    if (snapBuku.hasError) {
      return PesanKosong(
        ikon: Icons.error_outline,
        pesan: 'Gagal memuat buku.\n${AuthService.pesanError(snapBuku.error!)}',
      );
    }
    if (!snapBuku.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasil.isEmpty) {
      // REQ-F-2.7
      return const PesanKosong(ikon: Icons.search_off, pesan: 'Buku tidak ditemukan');
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: hasil.length,
      itemBuilder: (context, i) {
        final buku = hasil[i];
        final favorit = idFavorit.contains(buku.id);
        return KartuBuku(
          buku: buku,
          favorit: favorit,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DetailBukuScreen(uid: widget.uid, bukuId: buku.id),
            ),
          ),
          onFavorit: () => _ubahFavorit(buku, favorit),
        );
      },
    );
  }
}
