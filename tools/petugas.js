// Skrip bantu PETUGAS PERPUSTAKAAN (pengganti mengedit manual di Firebase Console).
//
// Cara pakai (di folder tools):
//   node petugas.js daftar                         -> lihat booking Aktif & Diambil
//   node petugas.js ambil   <idBooking> [tanggal]  -> buku diambil pengguna
//   node petugas.js kembali <idBooking> [tanggal]  -> buku dikembalikan
//
// [tanggal] opsional, format YYYY-MM-DD (misal 2026-12-01). Berguna untuk
// MENGUJI keterlambatan: catat pengambilan dengan tanggal lampau.

const { Timestamp, FieldValue } = require('firebase-admin/firestore');
const { db } = require('./koneksi');

const HARI_PINJAM = 7; // masa peminjaman (REQ-F-3.10)
const HARI_SUSPEND = 7; // sanksi keterlambatan (REQ-F-3.11)
const SATU_HARI = 24 * 60 * 60 * 1000;

function bacaTanggal(teks) {
  if (!teks) return new Date();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(teks)) {
    throw new Error(`Format tanggal "${teks}" salah. Gunakan YYYY-MM-DD.`);
  }
  return new Date(`${teks}T09:00:00+07:00`); // pukul 09.00 WIB
}

function tampil(tanggal) {
  return tanggal.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' });
}

async function daftar() {
  const snap = await db.collection('bookings').where('status', 'in', ['Aktif', 'Diambil']).get();
  if (snap.empty) {
    console.log('Tidak ada booking Aktif atau Diambil.');
    return;
  }
  for (const doc of snap.docs) {
    const b = doc.data();
    const user = await db.collection('users').doc(b.uid).get();
    const nama = user.exists ? `${user.data().namaLengkap} <${user.data().email}>` : b.uid;
    const batas =
      b.status === 'Aktif'
        ? `ambil sebelum ${tampil(b.batasAmbil.toDate())}`
        : `kembalikan sebelum ${tampil(b.batasKembali.toDate())}`;
    console.log(`- ${doc.id}\n    ${b.status} | ${b.judulBuku} | ${nama}\n    ${batas}`);
  }
}

async function ambil(idBooking, teksTanggal) {
  const waktuAmbil = bacaTanggal(teksTanggal);
  const batasKembali = new Date(waktuAmbil.getTime() + HARI_PINJAM * SATU_HARI);
  const bookingRef = db.collection('bookings').doc(idBooking);

  await db.runTransaction(async (tx) => {
    const bSnap = await tx.get(bookingRef);
    if (!bSnap.exists) throw new Error('Booking tidak ditemukan.');
    const b = bSnap.data();
    if (b.status !== 'Aktif') throw new Error(`Status booking ${b.status}, bukan Aktif.`);
    const bukuRef = db.collection('books').doc(b.bukuId);
    tx.update(bookingRef, {
      status: 'Diambil',
      waktuAmbil: Timestamp.fromDate(waktuAmbil),
      batasKembali: Timestamp.fromDate(batasKembali),
    });
    // Stok tersedia sudah berkurang saat booking; di sini hanya menandai dipinjam.
    tx.update(bukuRef, { dipinjam: FieldValue.increment(1) });
  });

  console.log(`Buku dicatat DIAMBIL pada ${tampil(waktuAmbil)}.`);
  console.log(`Batas pengembalian: ${tampil(batasKembali)}.`);
}

async function kembali(idBooking, teksTanggal) {
  const waktuKembali = bacaTanggal(teksTanggal);
  const bookingRef = db.collection('bookings').doc(idBooking);
  let terlambat = false;

  await db.runTransaction(async (tx) => {
    const bSnap = await tx.get(bookingRef);
    if (!bSnap.exists) throw new Error('Booking tidak ditemukan.');
    const b = bSnap.data();
    if (b.status !== 'Diambil') throw new Error(`Status booking ${b.status}, bukan Diambil.`);
    const bukuRef = db.collection('books').doc(b.bukuId);
    const bukuSnap = await tx.get(bukuRef);

    terlambat = waktuKembali > b.batasKembali.toDate();
    tx.update(bookingRef, {
      status: 'Dikembalikan',
      waktuKembali: Timestamp.fromDate(waktuKembali),
    });
    if (bukuSnap.exists) {
      const d = bukuSnap.data();
      tx.update(bukuRef, {
        stokTersedia: Math.min((d.stokTersedia || 0) + 1, d.stokTotal || 0),
        dipinjam: Math.max((d.dipinjam || 0) - 1, 0),
      });
    }
  });

  console.log(`Buku dicatat DIKEMBALIKAN pada ${tampil(waktuKembali)}.`);
  if (terlambat) {
    const akhir = new Date(waktuKembali.getTime() + HARI_SUSPEND * SATU_HARI);
    console.log(`TERLAMBAT: akun pengguna otomatis di-suspend sampai ${tampil(akhir)}.`);
  } else {
    console.log('Dikembalikan tepat waktu.');
  }
}

async function main() {
  const [perintah, id, tanggal] = process.argv.slice(2);
  if (perintah === 'daftar') return daftar();
  if ((perintah === 'ambil' || perintah === 'kembali') && id) {
    return perintah === 'ambil' ? ambil(id, tanggal) : kembali(id, tanggal);
  }
  console.log(
    'Perintah:\n' +
      '  node petugas.js daftar\n' +
      '  node petugas.js ambil <idBooking> [YYYY-MM-DD]\n' +
      '  node petugas.js kembali <idBooking> [YYYY-MM-DD]'
  );
}

main().catch((e) => {
  console.error('Gagal:', e.message);
  process.exit(1);
});
