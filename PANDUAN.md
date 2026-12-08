# Panduan Menjalankan Aplikasi SmartLib (Flutter + Firebase)

Panduan ini menjelaskan langkah demi langkah dari nol sampai aplikasi SmartLib
berjalan di emulator atau HP Android, lalu dibuat menjadi file APK.
Perkiraan waktu: 1–2 jam bila Flutter dan Android Studio belum terpasang.

---

## Isi folder proyek

```
smartlib/
├── lib/
│   ├── main.dart                 Titik awal aplikasi
│   ├── firebase_options.dart     (sementara, ditimpa di Langkah 6)
│   ├── models/                   Kelas Pengguna, Buku, Booking, Favorit (Class Diagram)
│   ├── services/                 AuthService & DataService (Communication Diagram)
│   ├── screens/                  10 layar sesuai wireframe
│   ├── widgets/                  Komponen tampilan (kartu buku, dialog, dll.)
│   └── utils/aturan.dart         Aturan: maks 3 buku, 24 jam, 7 hari, suspend 7 hari
├── test/aturan_booking_test.dart Uji otomatis aturan peminjaman
├── firestore.rules               Aturan keamanan database
├── tools/                        Skrip petugas: isi data buku & catat ambil/kembali
└── PANDUAN.md                    File ini
```

Hubungan kode dengan dokumen rancangan:

| Dokumen | Kode |
|---|---|
| Class Diagram (Pengguna, Buku, Booking, Favorit, StatusBooking, StatusBuku) | `lib/models/` |
| Communication Diagram (AuthService, DataService) | `lib/services/` |
| Activity Diagram & Wireframe (10 layar) | `lib/screens/` |
| Business Rules (SRS 5.5) | `lib/utils/aturan.dart`, `lib/models/booking.dart` |
| Security Requirements (SRS 5.3) | `firestore.rules` |

---

## Langkah 1 — Pasang alat yang dibutuhkan

Pasang semuanya sekali saja di komputer Anda:

1. **Git**: https://git-scm.com/downloads (dibutuhkan Flutter di Windows).
2. **Flutter SDK**: ikuti https://docs.flutter.dev/get-started/install
   (pilih sistem operasi Anda → Android). Ekstrak ke folder tanpa spasi,
   misalnya `C:\src\flutter`, lalu tambahkan `C:\src\flutter\bin` ke PATH.
3. **Android Studio**: https://developer.android.com/studio
   Saat pertama dibuka, biarkan ia memasang Android SDK. Lalu buka
   *More Actions → SDK Manager → SDK Tools* dan centang
   **Android SDK Command-line Tools**.
4. **Node.js versi LTS**: https://nodejs.org (untuk Firebase CLI dan skrip petugas).
5. (Opsional) **VS Code** + ekstensi **Flutter** untuk mengedit kode.

Buka terminal baru (Command Prompt/PowerShell/Terminal), lalu jalankan:

```bash
flutter doctor --android-licenses   # tekan y untuk semua
flutter doctor
```

Pastikan baris **Flutter** dan **Android toolchain** bertanda centang hijau.

---

## Langkah 2 — Siapkan folder proyek

1. Ekstrak `smartlib.zip` ke folder tanpa spasi, misalnya `C:\proyek\smartlib`.
2. Buka terminal **di dalam folder `smartlib`**:
   ```bash
   cd C:\proyek\smartlib
   ```
3. Buat folder Android (file milik kita tidak akan ditimpa):
   ```bash
   flutter create . --project-name smartlib --org id.ac.unj --platforms android
   ```
   Setelah ini muncul folder `android/`.

---

## Langkah 3 — Atur versi Android minimal

Firebase membutuhkan Android versi tertentu, dan SRS menetapkan Android 9.0 ke atas.

1. Buka file `android/app/build.gradle.kts`
   (pada Flutter versi lama namanya `android/app/build.gradle`).
2. Cari baris:
   ```kotlin
   minSdk = flutter.minSdkVersion
   ```
3. Ubah menjadi:
   ```kotlin
   minSdk = 28
   ```
   (28 = Android 9.0 sesuai SRS. Pada file `build.gradle` lama, tulis `minSdkVersion 28`.)
4. Buka `android/app/src/main/AndroidManifest.xml`, lalu:
   - Tambahkan baris izin internet **tepat di bawah** baris `<manifest ...>`:
     ```xml
     <uses-permission android:name="android.permission.INTERNET"/>
     ```
     (Tanpa ini, APK rilis bisa gagal terhubung ke Firebase.)
   - Ganti `android:label="smartlib"` menjadi `android:label="SmartLib"`
     agar nama aplikasi di HP tampil rapi.

---

## Langkah 4 — Buat proyek Firebase

1. Buka https://console.firebase.google.com dan masuk dengan akun Google.
2. Klik **Create a project / Add project**.
3. Nama proyek: `smartlib` (Firebase akan menambahkan kode unik, misalnya `smartlib-1a2b3`).
4. Google Analytics boleh **dimatikan**. Klik **Create project**.
5. Paket gratis (**Spark**) sudah cukup untuk prototipe ini.

---

## Langkah 5 — Aktifkan Authentication dan Firestore

**Authentication**
1. Menu kiri: **Build → Authentication → Get started**.
2. Tab **Sign-in method** → pilih **Email/Password** → aktifkan (Enable) → **Save**.

**Cloud Firestore**
1. Menu kiri: **Build → Firestore Database → Create database**.
2. Lokasi: **asia-southeast2 (Jakarta)**. Lokasi tidak bisa diubah setelahnya.
3. Pilih **Start in production mode** → **Create**.
4. Buka tab **Rules**, hapus semua isinya, lalu tempel seluruh isi file
   `firestore.rules` dari folder proyek. Klik **Publish**.

---

## Langkah 6 — Hubungkan aplikasi dengan Firebase

Jalankan di terminal (masih di folder `smartlib`):

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

- `firebase login` membuka browser; masuk dengan akun Google yang sama.
- Pada `flutterfire configure`: pilih proyek `smartlib-xxxx`, lalu pada pilihan
  platform **centang android saja** (spasi untuk memilih, Enter untuk lanjut).
- Perintah ini otomatis membuat `lib/firebase_options.dart` (menimpa file sementara)
  dan `android/app/google-services.json`.

> **Windows: `flutterfire` tidak dikenali?** Tambahkan
> `%LOCALAPPDATA%\Pub\Cache\bin` ke PATH, tutup terminal, buka lagi.
> Atau jalankan: `dart pub global run flutterfire_cli:flutterfire configure`.

---

## Langkah 7 — Unduh paket dan uji logika aturan

```bash
flutter pub get
flutter test
```

`flutter test` menjalankan 8 uji otomatis untuk aturan maksimal 3 buku,
masa pinjam 7 hari, dan suspend 7 hari. Semua harus **All tests passed!**

> Bila `flutter pub get` gagal karena versi paket, jalankan
> `flutter pub upgrade --major-versions`, lalu ulangi.

---

## Langkah 8 — Isi data buku contoh

Koleksi `books` diisi oleh petugas. Cara tercepat memakai skrip yang sudah disediakan:

1. Firebase Console → ikon roda gigi → **Project settings → Service accounts**.
2. Klik **Generate new private key** → **Generate key**. Sebuah file `.json` terunduh.
3. Ganti nama file itu menjadi `serviceAccountKey.json` dan pindahkan ke folder
   `smartlib/tools/`.
   > ⚠️ File ini adalah kunci admin. **Jangan** dibagikan, dikirim ke grup,
   > atau diunggah ke GitHub (sudah dimasukkan ke `.gitignore`).
4. Jalankan:
   ```bash
   cd tools
   npm install
   node seed.js
   cd ..
   ```
   Muncul pesan `Berhasil menyimpan 10 buku`. Cek di Firestore Database: koleksi `books`.

> Menjalankan `node seed.js` lagi akan **mengembalikan stok penuh**.
> Lakukan hanya saat menyiapkan data awal.

**Cara manual (tanpa skrip):** Firestore Database → **Start collection** → ID `books` →
tambah dokumen dengan field:
`judul` (string), `penulis` (string), `penerbit` (string), `tahunTerbit` (number),
`kategori` (string), `sinopsis` (string), `coverUrl` (string, boleh kosong),
`stokTotal` (number), `stokTersedia` (number, sama dengan stokTotal), `dipinjam` (number, 0).

---

## Langkah 9 — Jalankan aplikasi

1. Nyalakan emulator: Android Studio → **Device Manager** → buat perangkat
   (misalnya Pixel, Android 14) → tombol ▶.
   Atau pakai HP Android: aktifkan **Opsi Pengembang → USB debugging**, sambungkan kabel USB.
2. Di terminal (folder `smartlib`):
   ```bash
   flutter devices   # pastikan emulator/HP terdeteksi
   flutter run
   ```
   Kompilasi pertama memakan waktu beberapa menit. Saat aplikasi berjalan,
   tekan `r` di terminal untuk *hot reload* setelah mengubah kode.

---

## Langkah 10 — Uji skenario sesuai SRS

| No | Skenario | Hasil yang diharapkan | Kebutuhan |
|---|---|---|---|
| 1 | Daftar akun dengan sandi < 8 karakter | Muncul pesan kesalahan | REQ-F-1.2 |
| 2 | Daftar akun dengan data benar | Masuk ke Beranda, muncul "Halo, nama" | REQ-F-1.4, 1.6 |
| 3 | Tutup aplikasi lalu buka lagi | Langsung ke Beranda (sesi tersimpan) | REQ-F-1.9 |
| 4 | Profil → Keluar → **Batal** | Tetap di layar Profil | REQ-F-1.10 |
| 5 | Profil → Keluar → **Ya** | Kembali ke layar Login | REQ-F-1.8 |
| 6 | Login dengan sandi salah | "Email atau kata sandi salah." | REQ-F-1.7 |
| 7 | Cari "clean" / pilih kategori Novel | Daftar tersaring | REQ-F-2.3, 2.4 |
| 8 | Cari "xyz" | "Buku tidak ditemukan" | REQ-F-2.7 |
| 9 | Booking "Atomic Habits" (stok 1) | Berhasil + batas ambil 24 jam; status buku jadi Dipesan; tombol Booking hilang | REQ-F-3.1–3.3 |
| 10 | Booking buku yang sama lagi | Ditolak | REQ-F-3.5 |
| 11 | Booking sampai 3 buku, lalu buku ke-4 | Buku ke-4 ditolak: batas 3 buku | REQ-F-3.9 |
| 12 | Menu Booking → Batalkan | Status Dibatalkan, stok kembali | REQ-F-3.7 |
| 13 | Petugas catat ambil (Langkah 11) | Status Diambil + "Kembalikan sebelum" (7 hari) | REQ-F-3.10 |
| 14 | Petugas catat ambil dengan tanggal 10 hari lalu | Peringatan terlambat; booking baru ditolak | REQ-F-3.11 |
| 15 | Petugas catat kembali buku yang terlambat | Status Dikembalikan (terlambat); akun suspend 7 hari; booking ditolak | REQ-F-3.11 |
| 16 | Tambah/hapus favorit | Ikon hati berubah; daftar Favorit diperbarui | Fitur 4 |
| 17 | Edit Profil & Ubah Kata Sandi | Data/sandi berubah; sandi lama salah ditolak | Fitur 5 |

Untuk menguji **kedaluwarsa 24 jam** tanpa menunggu: di Firestore Console buka
dokumen booking Aktif, ubah field `batasAmbil` ke waktu kemarin, lalu buka menu
Booking di aplikasi. Status menjadi **Kedaluwarsa** dan stok kembali.

---

## Langkah 11 — Tugas petugas: catat pengambilan dan pengembalian

Sesuai rancangan, petugas tidak punya layar di aplikasi. Gunakan skrip berikut
(di folder `tools`, setelah Langkah 8):

```bash
node petugas.js daftar                     # lihat booking Aktif & Diambil beserta ID-nya
node petugas.js ambil   <idBooking>        # pengguna mengambil buku hari ini
node petugas.js kembali <idBooking>        # pengguna mengembalikan buku hari ini
```

Untuk **menguji keterlambatan**, tambahkan tanggal lampau (format YYYY-MM-DD):

```bash
node petugas.js ambil <idBooking> 2026-11-20     # batas kembali jadi 27 Nov
node petugas.js kembali <idBooking>              # dikembalikan hari ini -> terlambat -> suspend 7 hari
```

**Cara manual lewat Firebase Console** (bila tidak memakai skrip):

- *Saat buku diambil*: di dokumen `bookings/<id>` ubah `status` = `Diambil`,
  tambah `waktuAmbil` (timestamp). Di dokumen bukunya, tambah `dipinjam` +1.
- *Saat buku dikembalikan*: ubah `status` = `Dikembalikan`, tambah `waktuKembali`
  (timestamp). Di dokumen bukunya: `stokTersedia` +1 dan `dipinjam` −1.
- Batas kembali (7 hari) dan suspend (7 hari) dihitung otomatis oleh aplikasi.

---

## Langkah 12 — Buat file APK

```bash
flutter build apk --release
```

File hasil: `build/app/outputs/flutter-apk/app-release.apk`.
Kirim file ini ke HP Android lalu pasang (izinkan *Install unknown apps*).

---

## Masalah yang sering muncul

| Pesan / gejala | Penyebab | Solusi |
|---|---|---|
| `Firebase belum dikonfigurasi` | Langkah 6 belum dijalankan | Jalankan `flutterfire configure` |
| `minSdkVersion ... cannot be smaller than ...` | Langkah 3 belum dilakukan | Ubah `minSdk = 28` |
| `PERMISSION_DENIED` / "Akses ditolak" | Rules belum di-Publish | Ulangi Langkah 5 bagian Rules |
| "Metode Email/Password belum diaktifkan" | Authentication belum aktif | Ulangi Langkah 5 bagian Authentication |
| Beranda kosong "Buku tidak ditemukan" | Koleksi `books` kosong | Jalankan Langkah 8 |
| `File google-services.json is missing` | Konfigurasi Android belum dibuat | Jalankan ulang `flutterfire configure`, pilih android |
| `flutter pub get` gagal (version solving failed) | Versi paket | `flutter pub upgrade --major-versions` |
| Build lambat / gagal unduh Gradle | Koneksi internet | Ulangi `flutter run`; pastikan internet stabil |

Bila menemui error lain, salin **seluruh** pesan error dari terminal untuk ditanyakan.

---

## Catatan untuk dokumen rancangan

Implementasi menambahkan beberapa hal yang belum ada di Class Diagram
(dibutuhkan oleh revisi SRS tentang masa pinjam dan sanksi):

- **StatusBooking** ditambah nilai `Dikembalikan`.
- **Booking** ditambah atribut `judulBuku`, `waktuAmbil`, `batasKembali`, `waktuKembali`.
- **Buku** ditambah atribut `dipinjam` (pembeda status Dipesan dan Dipinjam).
- Suspend dihitung dari riwayat booking yang dikembalikan terlambat
  (tidak perlu atribut tambahan pada Pengguna).
