import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';
import 'dosen_list_screen.dart';
import 'login_screen.dart';
import 'mahasiswa_list_screen.dart';

class HomeScreen extends StatelessWidget {
  final Map? user;

  const HomeScreen({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> userMap =
        user != null ? Map<String, dynamic>.from(user!) : <String, dynamic>{};
    final email = (userMap['email'] ?? 'Pengguna Terautentikasi').toString();
    final name = (userMap['name'] ?? email).toString();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: buildGlassAppBar(
        title: 'Dashboard Utama',
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await ApiService().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LiquidGlassCard(
                  tintBurgundy: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'Selamat Datang di Aplikasi!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name == email ? email : '$name ($email)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: GlassTheme.greyText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                LiquidGlassButton(
                  label: 'CRUD Data Mahasiswa',
                  icon: Icons.people,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MahasiswaListScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                LiquidGlassButton(
                  label: 'CRUD Data Dosen',
                  icon: Icons.school,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DosenListScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}