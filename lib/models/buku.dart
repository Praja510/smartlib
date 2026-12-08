import 'package:cloud_firestore/cloud_firestore.dart';

import 'konversi.dart';

/// Enumerasi StatusBuku (Class Diagram).
enum StatusBuku {
  tersedia('Tersedia'),
  dipesan('Dipesan'),
  dipinjam('Dipinjam');

  final String label;
  const StatusBuku(this.label);
}

/// Kelas Buku (Class Diagram) - koleksi `books`.
/// Data buku diisi dan diubah oleh petugas; pengguna hanya membaca.
class Buku {
  final String id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final String kategori;
  final String sinopsis;
  final String coverUrl;
  final int stokTotal;
  final int stokTersedia;

  /// Jumlah eksemplar yang sedang dipinjam (diisi petugas saat buku diambil).
  /// Dipakai untuk membedakan status Dipesan dan Dipinjam.
  final int dipinjam;

  const Buku({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.kategori,
    required this.sinopsis,
    required this.coverUrl,
    required this.stokTotal,
    required this.stokTersedia,
    required this.dipinjam,
  });

  factory Buku.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Buku(
      id: doc.id,
      judul: keTeks(d['judul']),
      penulis: keTeks(d['penulis']),
      penerbit: keTeks(d['penerbit']),
      tahunTerbit: keAngka(d['tahunTerbit']),
      kategori: keTeks(d['kategori']),
      sinopsis: keTeks(d['sinopsis']),
      coverUrl: keTeks(d['coverUrl']),
      stokTotal: keAngka(d['stokTotal']),
      stokTersedia: keAngka(d['stokTersedia']),
      dipinjam: keAngka(d['dipinjam']),
    );
  }

  /// REQ-F-2.2: Tersedia bila stok tersedia > 0, selain itu Dipesan/Dipinjam.
  StatusBuku getStatus() {
    if (stokTersedia > 0) return StatusBuku.tersedia;
    if (dipinjam > 0) return StatusBuku.dipinjam;
    return StatusBuku.dipesan;
  }

  /// REQ-F-2.3: pencarian berdasarkan judul atau nama penulis.
  bool cocokDengan(String kataKunci) {
    final k = kataKunci.trim().toLowerCase();
    if (k.isEmpty) return true;
    return judul.toLowerCase().contains(k) || penulis.toLowerCase().contains(k);
  }
}
