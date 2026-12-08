import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// AuthService (Communication Diagram): penghubung layar dengan
/// Firebase Authentication untuk registrasi, login, logout, dan kata sandi.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// REQ-F-1.9: sesi tersimpan otomatis oleh Firebase Auth sampai logout.
  Stream<User?> get perubahanAuth => _auth.authStateChanges();

  User? get penggunaSaatIni => _auth.currentUser;

  /// REQ-F-1.1 s.d. 1.4: membuat akun lalu menyimpan profil ke `users`.
  Future<void> register({
    required String namaLengkap,
    required String email,
    required String nim,
    required String sandi,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: sandi,
    );
    final user = cred.user!;
    await user.updateDisplayName(namaLengkap.trim());
    await _db.collection('users').doc(user.uid).set({
      'namaLengkap': namaLengkap.trim(),
      'email': email.trim(),
      'nim': nim.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// REQ-F-1.6, 1.7
  Future<void> login({required String email, required String sandi}) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: sandi);

  /// REQ-F-1.8: dipanggil setelah pengguna memilih "Ya" pada dialog konfirmasi.
  Future<void> logout() => _auth.signOut();

  /// Autentikasi ulang dengan sandi lama, lalu memperbarui sandi.
  Future<void> ubahSandi({required String sandiLama, required String sandiBaru}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    final kredensial = EmailAuthProvider.credential(email: user.email!, password: sandiLama);
    await user.reauthenticateWithCredential(kredensial);
    await user.updatePassword(sandiBaru);
  }

  /// Menerjemahkan kode error Firebase menjadi pesan berbahasa Indonesia.
  static String pesanError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Email sudah terdaftar. Silakan gunakan email lain atau masuk.';
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'weak-password':
          return 'Kata sandi terlalu lemah.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return 'Email atau kata sandi salah.';
        case 'user-disabled':
          return 'Akun ini telah dinonaktifkan.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
        case 'requires-recent-login':
          return 'Sesi terlalu lama. Silakan keluar lalu masuk kembali.';
        case 'operation-not-allowed':
          return 'Metode Email/Password belum diaktifkan di Firebase Console.';
        case 'keychain-error':
          return 'Gagal mengakses Keychain macOS. Rebuild aplikasi.';
        default:
          return 'Terjadi kesalahan (${e.code}).';
      }
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Akses ditolak oleh aturan keamanan Firestore.';
      }
      if (e.code == 'unavailable') {
        return 'Server tidak dapat dihubungi. Periksa koneksi internet Anda.';
      }
      return 'Terjadi kesalahan (${e.code}).';
    }
    return 'Terjadi kesalahan: $e';
  }
}
