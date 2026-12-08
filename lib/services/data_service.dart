import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';
import '../models/buku.dart';
import '../models/favorit.dart';
import '../models/pengguna.dart';
import '../utils/aturan.dart';
import '../utils/format.dart';

/// Kesalahan yang pesannya boleh langsung ditampilkan ke pengguna.
class PesanException implements Exception {
  final String pesan;
  PesanException(this.pesan);
  @override
  String toString() => pesan;
}

/// DataService (Communication Diagram): penghubung layar dengan Cloud Firestore.
class DataService {
  DataService._();
  static final DataService instance = DataService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _books => _db.collection('books');
  CollectionReference<Map<String, dynamic>> get _bookings => _db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _favorites => _db.collection('favorites');

  // ---------------------------------------------------------------- Pengguna

  Stream<Pengguna?> streamPengguna(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? Pengguna.fromDoc(doc) : null);

  /// Kelas Pengguna: ubahProfil(nama, nim). Email tidak dapat diubah.
  Future<void> ubahProfil({
    required String uid,
    required String namaLengkap,
    required String nim,
  }) =>
      _users.doc(uid).set({
        'namaLengkap': namaLengkap.trim(),
        'nim': nim.trim(),
      }, SetOptions(merge: true));

  // -------------------------------------------------------------------- Buku

  /// REQ-F-2.1, 2.6: daftar buku diperbarui otomatis (snapshot listener).
  Stream<List<Buku>> streamBuku() => _books
      .orderBy('judul')
      .snapshots()
      .map((s) => s.docs.map(Buku.fromDoc).toList());

  Stream<Buku?> streamBukuById(String id) => _books
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Buku.fromDoc(doc) : null);

  // ----------------------------------------------------------------- Booking

  /// REQ-F-3.6: daftar booking milik pengguna, terbaru di atas.
  /// Diurutkan di aplikasi agar tidak memerlukan composite index.
  Stream<List<Booking>> streamBooking(String uid) => _bookings
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map((s) {
        final daftar = s.docs.map(Booking.fromDoc).toList();
        daftar.sort((a, b) => b.waktuBooking.compareTo(a.waktuBooking));
        return daftar;
      });

  Future<List<Booking>> ambilBooking(String uid) async {
    final s = await _bookings.where('uid', isEqualTo: uid).get();
    return s.docs.map(Booking.fromDoc).toList();
  }

  /// Kelas Booking: buat(uid, bukuId).
  /// Memeriksa aturan peminjaman, lalu mengurangi stok dan menyimpan booking
  /// dalam SATU transaksi Firestore (REQ-F-3.2). Mengembalikan batas ambil.
  Future<DateTime> buatBooking({required String uid, required Buku buku}) async {
    final sekarang = DateTime.now();
    final daftar = await ambilBooking(uid);
    final penolakan = AturanBooking.periksa(
      daftar,
      buku.id,
      sekarang,
      formatTanggal: formatTanggalJam,
    );
    if (penolakan != null) throw PesanException(penolakan);

    final bukuRef = _books.doc(buku.id);
    final bookingRef = _bookings.doc();
    final batasAmbil = sekarang.add(Aturan.batasAmbil);

    final berhasil = await _db.runTransaction<bool>((tx) async {
      final snap = await tx.get(bukuRef);
      final stok = (snap.data()?['stokTersedia'] as num?)?.toInt() ?? 0;
      if (!snap.exists || stok <= 0) return false;
      tx.update(bukuRef, {'stokTersedia': stok - 1});
      tx.set(bookingRef, {
        'uid': uid,
        'bukuId': buku.id,
        'judulBuku': buku.judul,
        'status': StatusBooking.aktif.label,
        'waktuBooking': Timestamp.fromDate(sekarang),
        'batasAmbil': Timestamp.fromDate(batasAmbil),
      });
      return true;
    });

    if (!berhasil) {
      throw PesanException('Maaf, stok buku ini baru saja habis.');
    }
    return batasAmbil;
  }

  /// Kelas Booking: batalkan(). REQ-F-3.7
  Future<void> batalkanBooking(Booking booking) async {
    final berhasil = await _ubahStatusDanKembalikanStok(
      booking.id,
      StatusBooking.dibatalkan,
    );
    if (!berhasil) {
      throw PesanException('Booking ini sudah tidak aktif sehingga tidak dapat dibatalkan.');
    }
  }

  /// Kelas Booking: periksaKedaluwarsa(). REQ-F-3.8
  /// Dipanggil saat aplikasi dibuka dan saat menu Booking dibuka
  /// (mekanisme "diperiksa oleh aplikasi saat dibuka" pada TBD List).
  Future<int> periksaKedaluwarsa(String uid) async {
    final sekarang = DateTime.now();
    final s = await _bookings
        .where('uid', isEqualTo: uid)
        .where('status', isEqualTo: StatusBooking.aktif.label)
        .get();
    var jumlah = 0;
    for (final doc in s.docs) {
      final b = Booking.fromDoc(doc);
      if (b.sudahLewatBatasAmbil(sekarang)) {
        final ok = await _ubahStatusDanKembalikanStok(b.id, StatusBooking.kedaluwarsa);
        if (ok) jumlah++;
      }
    }
    return jumlah;
  }

  /// Mengubah booking Aktif menjadi [statusBaru] dan menambah stok +1
  /// dalam satu transaksi. False bila booking sudah tidak Aktif.
  Future<bool> _ubahStatusDanKembalikanStok(
    String bookingId,
    StatusBooking statusBaru,
  ) {
    final bookingRef = _bookings.doc(bookingId);
    return _db.runTransaction<bool>((tx) async {
      // Semua pembacaan dilakukan sebelum penulisan (syarat transaksi Firestore).
      final bSnap = await tx.get(bookingRef);
      if (!bSnap.exists) return false;
      final booking = Booking.fromDoc(bSnap);
      if (booking.status != StatusBooking.aktif) return false;

      final bukuRef = _books.doc(booking.bukuId);
      final bukuSnap = await tx.get(bukuRef);

      tx.update(bookingRef, {'status': statusBaru.label});
      if (bukuSnap.exists) {
        final d = bukuSnap.data()!;
        final stok = (d['stokTersedia'] as num?)?.toInt() ?? 0;
        final total = (d['stokTotal'] as num?)?.toInt() ?? 0;
        if (stok < total) tx.update(bukuRef, {'stokTersedia': stok + 1});
      }
      return true;
    });
  }

  // ----------------------------------------------------------------- Favorit

  Stream<List<Favorit>> streamFavorit(String uid) => _favorites
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map((s) {
        final daftar = s.docs.map(Favorit.fromDoc).toList();
        daftar.sort((a, b) => (b.waktuDitambah ?? DateTime(0))
            .compareTo(a.waktuDitambah ?? DateTime(0)));
        return daftar;
      });

  /// Kelas Favorit: tambah(uid, bukuId).
  Future<void> tambahFavorit({required String uid, required String bukuId}) =>
      _favorites.doc(Favorit.buatId(uid, bukuId)).set({
        'uid': uid,
        'bukuId': bukuId,
        'waktuDitambah': FieldValue.serverTimestamp(),
      });

  /// Kelas Favorit: hapus(id).
  Future<void> hapusFavorit(String favoritId) => _favorites.doc(favoritId).delete();

  Future<void> ubahFavorit({
    required String uid,
    required String bukuId,
    required bool jadikanFavorit,
  }) =>
      jadikanFavorit
          ? tambahFavorit(uid: uid, bukuId: bukuId)
          : hapusFavorit(Favorit.buatId(uid, bukuId));
}
