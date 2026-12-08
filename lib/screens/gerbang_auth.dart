import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'shell_utama.dart';

/// Menentukan layar pertama: Login bila belum masuk, Beranda bila sudah.
/// Sesi tetap tersimpan walau aplikasi ditutup (REQ-F-1.9).
class GerbangAuth extends StatelessWidget {
  const GerbangAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.perubahanAuth,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return ShellUtama(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}
