import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/aturan.dart';
import '../utils/format.dart';
import '../widgets/kolom_sandi.dart';

/// WR-Registrasi. REQ-F-1.1 s.d. 1.5
class RegistrasiScreen extends StatefulWidget {
  const RegistrasiScreen({super.key});

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _nim = TextEditingController();
  final _sandi = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _memuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_nama, _email, _sandi, _konfirmasi]) {
      c.addListener(_perbarui);
    }
  }

  void _perbarui() => setState(() {});

  @override
  void dispose() {
    for (final c in [_nama, _email, _nim, _sandi, _konfirmasi]) {
      c.dispose();
    }
    super.dispose();
  }

  /// REQ-F-1.5: tombol Daftar nonaktif selama kolom wajib belum terisi.
  bool get _kolomWajibTerisi =>
      _nama.text.trim().isNotEmpty &&
      _email.text.trim().isNotEmpty &&
      _sandi.text.isNotEmpty &&
      _konfirmasi.text.isNotEmpty;

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      await AuthService.instance.register(
        namaLengkap: _nama.text,
        email: _email.text,
        nim: _nim.text,
        sandi: _sandi.text,
      );
      // Berhasil: tutup layar ini, GerbangAuth menampilkan Beranda.
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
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
      appBar: AppBar(title: const Text('Registrasi')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama lengkap wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                  if (!emailValid(v)) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nim,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'NIM (opsional)',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              KolomSandi(
                controller: _sandi,
                label: 'Kata sandi * (min. ${Aturan.minPanjangSandi} karakter)',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                  if (v.length < Aturan.minPanjangSandi) {
                    return 'Kata sandi minimal ${Aturan.minPanjangSandi} karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              KolomSandi(
                controller: _konfirmasi,
                label: 'Konfirmasi kata sandi *',
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    v != _sandi.text ? 'Konfirmasi kata sandi tidak sama' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: skema.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: (_kolomWajibTerisi && !_memuat) ? _daftar : null,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: _memuat
                    ? const SizedBox(
                        width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Daftar'),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun?'),
                  TextButton(
                    onPressed: _memuat ? null : () => Navigator.of(context).pop(),
                    child: const Text('Masuk'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
