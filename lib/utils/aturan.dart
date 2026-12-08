/// Aturan bisnis SmartLib sesuai SRS (Bagian 4.3 dan 5.5 Business Rules).
/// Ubah nilai di sini bila aturan perpustakaan berubah.
class Aturan {
  Aturan._();

  /// Maksimal buku yang dipegang pengguna sekaligus
  /// (booking Aktif + buku yang sedang dipinjam). REQ-F-3.9
  static const int maksBuku = 3;

  /// Batas waktu pengambilan buku setelah booking (1x24 jam). REQ-F-3.3
  static const Duration batasAmbil = Duration(hours: 24);

  /// Masa peminjaman sejak buku diambil (7 hari / 1 minggu). REQ-F-3.10
  static const Duration masaPinjam = Duration(days: 7);

  /// Lama penangguhan (suspend) akun bila terlambat mengembalikan. REQ-F-3.11
  static const Duration masaSuspend = Duration(days: 7);

  /// Panjang minimal kata sandi. REQ-F-1.2
  static const int minPanjangSandi = 8;
}
