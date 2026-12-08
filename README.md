# SmartLib

Prototype aplikasi seluler katalog dan booking buku perpustakaan menggunakan
Flutter dan Firebase (Authentication + Cloud Firestore).

Disusun oleh: M. Praja Dinata (1512622039)

**Mulai dari sini:** baca [PANDUAN.md](PANDUAN.md) untuk langkah instalasi,
konfigurasi Firebase, menjalankan aplikasi, pengujian, dan membuat APK.

## Fitur

- Registrasi, login, sesi tersimpan, logout dengan dialog konfirmasi
- Katalog buku real-time, pencarian judul/penulis, filter kategori
- Detail buku dan booking (stok terkunci 1x24 jam, transaksi Firestore)
- Batas 3 buku per pengguna, masa pinjam 7 hari sejak buku diambil
- Sanksi suspend 7 hari bila terlambat mengembalikan buku
- Daftar booking, pembatalan, kedaluwarsa otomatis
- Buku favorit, profil, ubah kata sandi, bantuan
