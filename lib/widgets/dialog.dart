import 'package:flutter/material.dart';

/// Dialog konfirmasi umum. Mengembalikan true bila pengguna memilih [teksYa].
Future<bool> tampilkanKonfirmasi(
  BuildContext context, {
  required String judul,
  required String pesan,
  String teksYa = 'Ya',
  String teksBatal = 'Batal',
  bool berbahaya = false,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(teksBatal),
        ),
        FilledButton(
          style: berbahaya
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(teksYa),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// REQ-F-1.10: dialog konfirmasi sebelum keluar dari aplikasi.
Future<bool> konfirmasiKeluar(BuildContext context) => tampilkanKonfirmasi(
      context,
      judul: 'Keluar',
      pesan: 'Apakah Anda yakin ingin keluar?',
      teksYa: 'Ya',
      teksBatal: 'Batal',
      berbahaya: true,
    );

/// Dialog informasi dengan satu tombol OK.
Future<void> tampilkanInfo(
  BuildContext context, {
  required String judul,
  required String pesan,
  IconData? ikon,
}) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: ikon == null ? null : Icon(ikon),
        title: Text(judul),
        content: Text(pesan),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

/// Snackbar singkat untuk pesan berhasil/gagal.
void tampilkanPesan(BuildContext context, String pesan, {bool gagal = false}) {
  final skema = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: gagal ? skema.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
