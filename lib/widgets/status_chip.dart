import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/buku.dart';

/// Label kecil berwarna untuk status buku dan status booking.
class StatusChip extends StatelessWidget {
  final String label;
  final Color warna;

  const StatusChip({super.key, required this.label, required this.warna});

  factory StatusChip.buku(StatusBuku status) {
    final warna = switch (status) {
      StatusBuku.tersedia => const Color(0xFF2E7D32),
      StatusBuku.dipesan => const Color(0xFFEF6C00),
      StatusBuku.dipinjam => const Color(0xFFC62828),
    };
    return StatusChip(label: status.label, warna: warna);
  }

  factory StatusChip.booking(StatusBooking status) {
    final warna = switch (status) {
      StatusBooking.aktif => const Color(0xFF1565C0),
      StatusBooking.diambil => const Color(0xFF6A1B9A),
      StatusBooking.dikembalikan => const Color(0xFF2E7D32),
      StatusBooking.dibatalkan => const Color(0xFF616161),
      StatusBooking.kedaluwarsa => const Color(0xFFC62828),
    };
    return StatusChip(label: status.label, warna: warna);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.withAlpha(120)),
      ),
      child: Text(
        label,
        style: TextStyle(color: warna, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
