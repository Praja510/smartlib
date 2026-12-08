// Mengisi koleksi "books" dengan data buku contoh dari buku_contoh.json.
// Cara pakai (di folder tools):  node seed.js
// Buku dengan id yang sama akan ditimpa (stok dikembalikan penuh).

const { db } = require('./koneksi');
const daftarBuku = require('./buku_contoh.json');

async function main() {
  const batch = db.batch();
  for (const buku of daftarBuku) {
    const { id, ...data } = buku;
    batch.set(db.collection('books').doc(id), {
      ...data,
      coverUrl: data.coverUrl || '',
      stokTersedia: data.stokTotal,
      dipinjam: 0,
    });
  }
  await batch.commit();
  console.log(`Berhasil menyimpan ${daftarBuku.length} buku ke koleksi "books".`);
}

main().catch((e) => {
  console.error('Gagal mengisi data:', e.message);
  process.exit(1);
});
