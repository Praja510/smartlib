import 'package:cloud_firestore/cloud_firestore.dart';

import 'konversi.dart';

/// Kelas Pengguna (Class Diagram) - koleksi `users`.
/// Kata sandi tidak disimpan di sini karena dikelola Firebase Authentication.
class Pengguna {
  final String uid;
  final String namaLengkap;
  final String email;
  final String nim;
  final DateTime? createdAt;

  const Pengguna({
    required this.uid,
    required this.namaLengkap,
    required this.email,
    required this.nim,
    this.createdAt,
  });

  factory Pengguna.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Pengguna(
      uid: doc.id,
      namaLengkap: keTeks(d['namaLengkap']),
      email: keTeks(d['email']),
      nim: keTeks(d['nim']),
      createdAt: keWaktu(d['createdAt']),
    );
  }
}
