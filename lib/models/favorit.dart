import 'package:cloud_firestore/cloud_firestore.dart';

import 'konversi.dart';

/// Kelas Favorit (Class Diagram) - koleksi `favorites`.
/// ID dokumen dibuat `uid_bukuId` agar satu buku hanya sekali difavoritkan.
class Favorit {
  final String id;
  final String uid;
  final String bukuId;
  final DateTime? waktuDitambah;

  const Favorit({
    required this.id,
    required this.uid,
    required this.bukuId,
    this.waktuDitambah,
  });

  factory Favorit.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Favorit(
      id: doc.id,
      uid: keTeks(d['uid']),
      bukuId: keTeks(d['bukuId']),
      waktuDitambah: keWaktu(d['waktuDitambah']),
    );
  }

  static String buatId(String uid, String bukuId) => '${uid}_$bukuId';
}
