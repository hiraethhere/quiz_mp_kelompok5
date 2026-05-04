import 'package:flutter/material.dart';

import '../utils/theme_controller.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white, size: 46),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'CRUD Mahasiswa Firebase',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aplikasi praktikum Flutter yang menunjukkan login Firebase Authentication dan operasi CRUD data mahasiswa menggunakan Cloud Firestore.',
                    style: TextStyle(color: Colors.white.withOpacity(0.84), height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _FeatureItem(icon: Icons.login_rounded, text: 'Login menggunakan email dan password'),
                    _FeatureItem(icon: Icons.lock_reset_rounded, text: 'Fitur lupa password melalui email Firebase'),
                    _FeatureItem(icon: Icons.storage_rounded, text: 'CRUD data mahasiswa ke Cloud Firestore'),
                    _FeatureItem(icon: Icons.image_outlined, text: 'Upload foto mahasiswa untuk personalisasi data'),
                    _FeatureItem(icon: Icons.search_rounded, text: 'Search berdasarkan nama atau NIM'),
                    _FeatureItem(icon: Icons.filter_alt_outlined, text: 'Filter hobi dan urutkan data berdasarkan nama'),
                    _FeatureItem(icon: Icons.dark_mode_outlined, text: 'Toggle tema dark dan light mode'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeController.themeMode,
              builder: (context, themeMode, child) {
                final isDark = themeMode == ThemeMode.dark;

                return Card(
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    secondary: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Aktifkan untuk tampilan yang lebih modern.'),
                    value: isDark,
                    onChanged: ThemeController.changeTheme,
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identitas Praktikum',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    const Text('Nama Mahasiswa: isi nama Anda'),
                    const Text('Kelas: isi kelas Anda'),
                    const Text('Materi: Flutter dan Firebase'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
