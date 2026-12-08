import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/aturan.dart';
import 'konversi.dart';

/// Enumerasi StatusBooking (Class Diagram).
/// `dikembalikan` ditambahkan untuk mencatat pengembalian buku
/// (dibutuhkan aturan masa pinjam 7 hari dan sanksi keterlambatan).
enum StatusBooking {
  aktif('Aktif'),
  diambil('Diambil'),
  dikembalikan('Dikembalikan'),
  dibatalkan('Dibatalkan'),
  kedaluwarsa('Kedaluwarsa');

  final String label;
  const StatusBooking(this.label);

  static StatusBooking dariTeks(String teks) => StatusBooking.values.firstWhere(
        (s) => s.label.toLowerCase() == teks.toLowerCase(),
        orElse: () => StatusBooking.aktif,
      );
}

/// Kelas Booking (Class Diagram) - koleksi `bookings`.
class Booking {
  final String id;
  final String uid;
  final String bukuId;
  final String judulBuku;
  final StatusBooking status;
  final DateTime waktuBooking;
  final DateTime batasAmbil;

  /// Diisi petugas ketika buku diambil di perpustakaan.
  final DateTime? waktuAmbil;

  /// Diisi petugas ketika buku dikembalikan.
  final DateTime? waktuKembali;

  final DateTime? _batasKembaliTersimpan;

  const Booking({
    required this.id,
    required this.uid,
    required this.bukuId,
    required this.judulBuku,
    required this.status,
    required this.waktuBooking,
    required this.batasAmbil,
    this.waktuAmbil,
    this.waktuKembali,
    DateTime? batasKembali,
  }) : _batasKembaliTersimpan = batasKembali;

  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final waktuBooking = keWaktu(d['waktuBooking']) ?? DateTime.now();
    return Booking(
      id: doc.id,
      uid: keTeks(d['uid']),
      bukuId: keTeks(d['bukuId']),
      judulBuku: keTeks(d['judulBuku']),
      status: StatusBooking.dariTeks(keTeks(d['status'])),
      waktuBooking: waktuBooking,
      batasAmbil: keWaktu(d['batasAmbil']) ?? waktuBooking.add(Aturan.batasAmbil),
      waktuAmbil: keWaktu(d['waktuAmbil']),
      waktuKembali: keWaktu(d['waktuKembali']),
      batasKembali: keWaktu(d['batasKembali']),
    );
  }

  /// Batas pengembalian = waktu ambil + 7 hari (REQ-F-3.10).
  /// Bila petugas tidak mengisi `batasKembali`, nilainya dihitung otomatis.
  DateTime? get batasKembali =>
      _batasKembaliTersimpan ?? waktuAmbil?.add(Aturan.masaPinjam);

  /// Booking Aktif yang sudah melewati batas ambil 1x24 jam.
  bool sudahLewatBatasAmbil(DateTime sekarang) =>
      status == StatusBooking.aktif && sekarang.isAfter(batasAmbil);

  /// Buku yang sedang "dipegang" pengguna: booking Aktif yang belum
  /// kedaluwarsa, atau buku yang sudah diambil dan belum dikembalikan.
  bool memegangBuku(DateTime sekarang) =>
      (status == StatusBooking.aktif && !sudahLewatBatasAmbil(sekarang)) ||
      status == StatusBooking.diambil;

  /// Buku sudah diambil dan melewati batas pengembalian.
  bool terlambatKembali(DateTime sekarang) =>
      status == StatusBooking.diambil &&
      batasKembali != null &&
      sekarang.isAfter(batasKembali!);

  /// Buku dikembalikan melewati batas pengembalian.
  bool dikembalikanTerlambat() =>
      status == StatusBooking.dikembalikan &&
      waktuKembali != null &&
      batasKembali != null &&
      waktuKembali!.isAfter(batasKembali!);
}

/// Aturan peminjaman (REQ-F-3.4, 3.5, 3.9, 3.10, 3.11) dalam satu tempat
/// agar mudah diuji tanpa Firebase.
class AturanBooking {
  AturanBooking._();

  /// Akhir masa suspend: 7 hari sejak buku yang terlambat dikembalikan.
  /// Null bila pengguna tidak pernah terlambat.
  static DateTime? suspendSampai(List<Booking> daftar) {
    DateTime? hasil;
    for (final b in daftar) {
      if (!b.dikembalikanTerlambat()) continue;
      final akhir = b.waktuKembali!.add(Aturan.masaSuspend);
      if (hasil == null || akhir.isAfter(hasil)) hasil = akhir;
    }
    return hasil;
  }

  static bool sedangSuspend(List<Booking> daftar, DateTime sekarang) {
    final akhir = suspendSampai(daftar);
    return akhir != null && sekarang.isBefore(akhir);
  }

  static int jumlahDipegang(List<Booking> daftar, DateTime sekarang) =>
      daftar.where((b) => b.memegangBuku(sekarang)).length;

  /// Mengembalikan pesan penolakan, atau null bila booking boleh dilakukan.
  static String? periksa(
    List<Booking> daftar,
    String bukuId,
    DateTime sekarang, {
    String Function(DateTime)? formatTanggal,
  }) {
    final akhirSuspend = suspendSampai(daftar);
    if (akhirSuspend != null && sekarang.isBefore(akhirSuspend)) {
      final tgl = formatTanggal?.call(akhirSuspend) ?? akhirSuspend.toString();
      return 'Akun Anda sedang ditangguhkan (suspend) karena terlambat '
          'mengembalikan buku. Anda dapat melakukan booking kembali setelah $tgl.';
    }
    if (daftar.any((b) => b.terlambatKembali(sekarang))) {
      return 'Anda memiliki buku yang melewati batas pengembalian. '
          'Kembalikan buku tersebut terlebih dahulu.';
    }
    if (jumlahDipegang(daftar, sekarang) >= Aturan.maksBuku) {
      return 'Batas maksimal ${Aturan.maksBuku} buku telah tercapai. '
          'Kembalikan buku terlebih dahulu sebelum meminjam kembali.';
    }
    if (daftar.any((b) => b.bukuId == bukuId && b.memegangBuku(sekarang))) {
      return 'Anda masih memiliki booking atau pinjaman aktif untuk buku ini.';
    }
    return null;
  }
}
