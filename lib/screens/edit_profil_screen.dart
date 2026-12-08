import 'package:flutter/material.dart';

import '../models/pengguna.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/dialog.dart';

/// WR-Edit Profil: ubah nama lengkap dan NIM. Email hanya-baca.
class EditProfilScreen extends StatefulWidget {
  final Pengguna pengguna;
  const EditProfilScreen({super.key, required this.pengguna});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengguna.namaLengkap);
  late final _nim = TextEditingController(text: widget.pengguna.nim);
  bool _memuat = false;

  @override
  void dispose() {
    _nama.dispose();
    _nim.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _memuat = true);
    try {
      await DataService.instance.ubahProfil(
        uid: widget.pengguna.uid,
        namaLengkap: _nama.text,
        nim: _nim.text,
      );
      if (!mounted) return;
      tampilkanPesan(context, 'Profil berhasil diperbarui');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e), gagal: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama lengkap wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nim,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'NIM (opsional)',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.pengguna.email,
              readOnly: true,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Email (tidak dapat diubah)',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _memuat ? null : _simpan,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _memuat
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _memuat ? null : () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
