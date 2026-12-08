import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/aturan.dart';
import '../widgets/dialog.dart';
import '../widgets/kolom_sandi.dart';

/// WR-Ubah Kata Sandi (Activity Diagram 12).
class UbahSandiScreen extends StatefulWidget {
  const UbahSandiScreen({super.key});

  @override
  State<UbahSandiScreen> createState() => _UbahSandiScreenState();
}

class _UbahSandiScreenState extends State<UbahSandiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _memuat = false;
  String? _error;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      await AuthService.instance.ubahSandi(sandiLama: _lama.text, sandiBaru: _baru.text);
      if (!mounted) return;
      tampilkanPesan(context, 'Kata sandi berhasil diubah');
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      final salahSandi = ['wrong-password', 'invalid-credential', 'INVALID_LOGIN_CREDENTIALS']
          .contains(e.code);
      if (mounted) {
        setState(() =>
            _error = salahSandi ? 'Kata sandi lama salah.' : AuthService.pesanError(e));
      }
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Kata Sandi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            KolomSandi(
              controller: _lama,
              label: 'Kata sandi lama',
              validator: (v) => (v == null || v.isEmpty) ? 'Kata sandi lama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            KolomSandi(
              controller: _baru,
              label: 'Kata sandi baru (min. ${Aturan.minPanjangSandi} karakter)',
              validator: (v) {
                if (v == null || v.isEmpty) return 'Kata sandi baru wajib diisi';
                if (v.length < Aturan.minPanjangSandi) {
                  return 'Kata sandi minimal ${Aturan.minPanjangSandi} karakter';
                }
                if (v == _lama.text) return 'Kata sandi baru harus berbeda dari yang lama';
                return null;
              },
            ),
            const SizedBox(height: 16),
            KolomSandi(
              controller: _konfirmasi,
              label: 'Konfirmasi kata sandi baru',
              textInputAction: TextInputAction.done,
              validator: (v) => v != _baru.text ? 'Konfirmasi kata sandi tidak sama' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: skema.error)),
            ],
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
