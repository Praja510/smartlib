import 'package:flutter/material.dart';

import '../services/data_service.dart';
import 'beranda_screen.dart';
import 'daftar_booking_screen.dart';
import 'favorit_screen.dart';
import 'profil_screen.dart';

/// Kerangka utama setelah login dengan bilah navigasi bawah:
/// Beranda, Booking, Favorit, dan Profil (WR-Beranda).
class ShellUtama extends StatefulWidget {
  final String uid;
  const ShellUtama({super.key, required this.uid});

  @override
  State<ShellUtama> createState() => _ShellUtamaState();
}

class _ShellUtamaState extends State<ShellUtama> {
  int _indeks = 0;

  @override
  void initState() {
    super.initState();
    _periksaKedaluwarsa();
  }

  /// REQ-F-3.8: dijalankan saat aplikasi dibuka dan saat menu Booking dibuka.
  Future<void> _periksaKedaluwarsa() async {
    try {
      await DataService.instance.periksaKedaluwarsa(widget.uid);
    } catch (e) {
      debugPrint('Pemeriksaan kedaluwarsa gagal: $e');
    }
  }

  void _pilihMenu(int i) {
    setState(() => _indeks = i);
    if (i == 1) _periksaKedaluwarsa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indeks,
        children: [
          BerandaScreen(uid: widget.uid),
          DaftarBookingScreen(uid: widget.uid),
          FavoritScreen(uid: widget.uid),
          ProfilScreen(uid: widget.uid),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeks,
        onDestinationSelected: _pilihMenu,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Booking'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorit'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
