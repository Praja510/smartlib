import 'package:flutter_test/flutter_test.dart';
import 'package:smartlib/models/booking.dart';

/// Uji aturan peminjaman tanpa Firebase. Jalankan dengan: flutter test
void main() {
  final sekarang = DateTime(2026, 12, 7, 10);

  Booking buat(
    String bukuId,
    StatusBooking status, {
    DateTime? waktuBooking,
    DateTime? waktuAmbil,
    DateTime? waktuKembali,
  }) {
    final wb = waktuBooking ?? sekarang.subtract(const Duration(hours: 1));
    return Booking(
      id: 'id-$bukuId-${status.name}',
      uid: 'u1',
      bukuId: bukuId,
      judulBuku: 'Buku $bukuId',
      status: status,
      waktuBooking: wb,
      batasAmbil: wb.add(const Duration(hours: 24)),
      waktuAmbil: waktuAmbil,
      waktuKembali: waktuKembali,
    );
  }

  test('boleh booking bila belum memegang buku', () {
    expect(AturanBooking.periksa([], 'b1', sekarang), isNull);
  });

  test('ditolak bila sudah memegang 3 buku (booking aktif + dipinjam)', () {
    final daftar = [
      buat('a', StatusBooking.aktif),
      buat('b', StatusBooking.aktif),
      buat('c', StatusBooking.diambil, waktuAmbil: sekarang.subtract(const Duration(days: 1))),
    ];
    expect(AturanBooking.jumlahDipegang(daftar, sekarang), 3);
    expect(AturanBooking.periksa(daftar, 'd', sekarang), contains('maksimal 3'));
  });

  test('booking aktif yang lewat 24 jam tidak dihitung', () {
    final lama = sekarang.subtract(const Duration(hours: 30));
    final daftar = [buat('a', StatusBooking.aktif, waktuBooking: lama)];
    expect(AturanBooking.jumlahDipegang(daftar, sekarang), 0);
  });

  test('ditolak bila buku yang sama masih aktif', () {
    final daftar = [buat('a', StatusBooking.aktif)];
    expect(AturanBooking.periksa(daftar, 'a', sekarang), isNotNull);
  });

  test('batas kembali = waktu ambil + 7 hari', () {
    final ambil = DateTime(2026, 12, 1, 9);
    final b = buat('a', StatusBooking.diambil, waktuAmbil: ambil);
    expect(b.batasKembali, DateTime(2026, 12, 8, 9));
  });

  test('ditolak bila ada buku yang terlambat dikembalikan', () {
    final daftar = [
      buat('a', StatusBooking.diambil, waktuAmbil: sekarang.subtract(const Duration(days: 8))),
    ];
    expect(AturanBooking.periksa(daftar, 'b', sekarang), contains('melewati batas'));
  });

  test('suspend 7 hari sejak buku terlambat dikembalikan', () {
    final ambil = DateTime(2026, 11, 20);
    final kembali = DateTime(2026, 12, 2); // batas 27 Nov -> terlambat
    final daftar = [
      buat('a', StatusBooking.dikembalikan, waktuAmbil: ambil, waktuKembali: kembali),
    ];
    expect(AturanBooking.suspendSampai(daftar), DateTime(2026, 12, 9));
    expect(AturanBooking.sedangSuspend(daftar, sekarang), isTrue);
    expect(AturanBooking.periksa(daftar, 'b', sekarang), contains('suspend'));
    expect(AturanBooking.sedangSuspend(daftar, DateTime(2026, 12, 10)), isFalse);
  });

  test('tidak suspend bila dikembalikan tepat waktu', () {
    final daftar = [
      buat('a', StatusBooking.dikembalikan,
          waktuAmbil: DateTime(2026, 12, 1), waktuKembali: DateTime(2026, 12, 5)),
    ];
    expect(AturanBooking.suspendSampai(daftar), isNull);
    expect(AturanBooking.periksa(daftar, 'b', sekarang), isNull);
  });
}
