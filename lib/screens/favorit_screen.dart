import 'package:flutter/material.dart';

import '../models/buku.dart';
import '../models/favorit.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/dialog.dart';
import '../widgets/kartu_buku.dart';
import '../widgets/pesan_kosong.dart';
import 'detail_buku_screen.dart';

/// WR-Buku Favorit: daftar favorit beserta status ketersediaan dan tombol Hapus.
class FavoritScreen extends StatefulWidget {
  final String uid;
  const FavoritScreen({super.key, required this.uid});

  @override
  State<FavoritScreen> createState() => _FavoritScreenState();
}

class _FavoritScreenState extends State<FavoritScreen> {
  late final Stream<List<Favorit>> _streamFavorit =
      DataService.instance.streamFavorit(widget.uid);
  late final Stream<List<Buku>> _streamBuku = DataService.instance.streamBuku();

  Future<void> _hapus(Favorit f) async {
    try {
      await DataService.instance.hapusFavorit(f.id);
      if (mounted) tampilkanPesan(context, 'Dihapus dari favorit');
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buku Favorit')),
      body: StreamBuilder<List<Buku>>(
        stream: _streamBuku,
        builder: (context, snapBuku) {
          return StreamBuilder<List<Favorit>>(
            stream: _streamFavorit,
            builder: (context, snapFav) {
              final error = snapFav.error ?? snapBuku.error;
              if (error != null) {
                return PesanKosong(
                    ikon: Icons.error_outline, pesan: AuthService.pesanError(error));
              }
              if (!snapFav.hasData || !snapBuku.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final petaBuku = {for (final b in snapBuku.data!) b.id: b};
              // Lewati favorit yang bukunya sudah dihapus petugas.
              final daftar = snapFav.data!.where((f) => petaBuku.containsKey(f.bukuId)).toList();
              if (daftar.isEmpty) {
                return const PesanKosong(
                    ikon: Icons.favorite_border, pesan: 'Belum ada buku favorit');
              }
              return ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                itemCount: daftar.length,
                itemBuilder: (context, i) {
                  final f = daftar[i];
                  final buku = petaBuku[f.bukuId]!;
                  return KartuBuku(
                    buku: buku,
                    favorit: true,
                    ikonAksi: Icons.delete_outline,
                    tooltipAksi: 'Hapus',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailBukuScreen(uid: widget.uid, bukuId: buku.id),
                      ),
                    ),
                    onFavorit: () => _hapus(f),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
