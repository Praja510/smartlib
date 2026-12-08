// Koneksi ke Firebase memakai kunci Service Account (akses admin/petugas).
// File kunci "serviceAccountKey.json" diunduh dari Firebase Console >
// Project settings > Service accounts > Generate new private key.
// JANGAN membagikan atau mengunggah file kunci ini ke mana pun.

const fs = require('fs');
const path = require('path');
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const lokasiKunci = path.join(__dirname, 'serviceAccountKey.json');

if (!fs.existsSync(lokasiKunci)) {
  console.error(
    'File serviceAccountKey.json tidak ditemukan di folder tools.\n' +
      'Unduh dari Firebase Console > Project settings > Service accounts > ' +
      'Generate new private key, lalu simpan dengan nama serviceAccountKey.json ' +
      'di folder tools (lihat PANDUAN.md langkah 8).'
  );
  process.exit(1);
}

initializeApp({ credential: cert(require(lokasiKunci)) });

module.exports = { db: getFirestore() };
