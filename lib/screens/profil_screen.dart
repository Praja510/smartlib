import 'package:flutter/material.dart';

import '../models/pengguna.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/dialog.dart';
import 'bantuan_screen.dart';
import 'edit_profil_screen.dart';
import 'ubah_sandi_screen.dart';

/// WR-Profil: data akun serta tombol Edit Profil, Ubah Kata Sandi, Bantuan, Keluar.
class ProfilScreen extends StatefulWidget {
  final String uid;
  const ProfilScreen({super.key, required this.uid});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late final Stream<Pengguna?> _stream = DataService.instance.streamPengguna(widget.uid);

  /// REQ-F-1.8 dan 1.10: konfirmasi dulu, baru akhiri sesi.
  Future<void> _keluar() async {
    final yakin = await konfirmasiKeluar(context);
    if (!yakin) return; // Batal: tetap di layar Profil.
    await AuthService.instance.logout();
    // GerbangAuth otomatis menampilkan layar Login.
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: StreamBuilder<Pengguna?>(
        stream: _stream,
        builder: (context, snap) {
          final p = snap.data;
          final authUser = AuthService.instance.penggunaSaatIni;
          final nama = (p?.namaLengkap ?? authUser?.displayName ?? '').trim();
          final email = p?.email ?? authUser?.email ?? '';
          final nim = p?.nim ?? '';
          final penggunaProfil = p ??
              (authUser != null
                  ? Pengguna(
                      uid: authUser.uid,
                      namaLengkap: authUser.displayName ?? '',
                      email: authUser.email ?? '',
                      nim: '',
                    )
                  : null);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Center(
                child: CircleAvatar(
                  radius: 40,
                  child: Text(
                    nama.isEmpty ? '?' : nama[0].toUpperCase(),
                    style: teks.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(nama.isEmpty ? '-' : nama,
                  textAlign: TextAlign.center, style: teks.titleLarge),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(email.isEmpty ? '-' : email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: const Text('NIM'),
                      subtitle: Text(nim.isEmpty ? '-' : nim),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Edit Profil'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: penggunaProfil == null
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EditProfilScreen(pengguna: penggunaProfil),
                                ),
                              ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.lock_reset_outlined),
                      title: const Text('Ubah Kata Sandi'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const UbahSandiScreen()),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Bantuan'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const BantuanScreen()),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.logout, color: skema.error),
                      title: Text('Keluar', style: TextStyle(color: skema.error)),
                      onTap: _keluar,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
