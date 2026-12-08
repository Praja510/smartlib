import 'package:cloud_firestore/cloud_firestore.dart';

/// Membaca Timestamp Firestore menjadi DateTime (null bila kosong).
DateTime? keWaktu(dynamic nilai) {
  if (nilai is Timestamp) return nilai.toDate();
  if (nilai is DateTime) return nilai;
  return null;
}

/// Membaca angka Firestore (int/double) menjadi int.
int keAngka(dynamic nilai) => nilai is num ? nilai.toInt() : 0;

/// Membaca teks Firestore (string kosong bila null).
String keTeks(dynamic nilai) => nilai == null ? '' : nilai.toString();
