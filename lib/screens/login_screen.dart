import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/kolom_sandi.dart';
import 'registrasi_screen.dart';

/// WR-Login. REQ-F-1.5 s.d. 1.7
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _memuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Agar tombol Masuk aktif/nonaktif mengikuti isi kolom (REQ-F-1.5).
    _email.addListener(_perbarui);
    _sandi.addListener(_perbarui);
  }

  void _perbarui() => setState(() {});

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  bool get _bisaMasuk =>
      _email.text.trim().isNotEmpty && _sandi.text.isNotEmpty && !_memuat;

  Future<void> _masuk() async {
    if (!_bisaMasuk) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      await AuthService.instance.login(email: _email.text, sandi: _sandi.text);
      // Berhasil: GerbangAuth otomatis menampilkan Beranda.
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.local_library_rounded, size: 72, color: skema.primary),
                const SizedBox(height: 12),
                Text('SmartLib',
                    textAlign: TextAlign.center,
                    style: teks.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text('Katalog dan booking buku perpustakaan',
                    textAlign: TextAlign.center,
                    style: teks.bodyMedium?.copyWith(color: skema.onSurfaceVariant)),
                const SizedBox(height: 32),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                KolomSandi(
                  controller: _sandi,
                  label: 'Kata sandi',
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _masuk(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: skema.error)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _bisaMasuk ? _masuk : null,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: _memuat
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Masuk'),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum punya akun?'),
                    TextButton(
                      onPressed: _memuat
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
                              ),
                      child: const Text('Daftar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
