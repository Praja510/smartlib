import 'package:intl/intl.dart';

/// Contoh: 7 Des 2026, 18.39
String formatTanggalJam(DateTime waktu) =>
    DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(waktu);

/// Contoh: 7 Desember 2026
String formatTanggal(DateTime waktu) =>
    DateFormat('d MMMM yyyy', 'id_ID').format(waktu);

/// Validasi format email sederhana. REQ-F-1.2
bool emailValid(String email) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
