// lib/features/home/home_screen.dart

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Delcom Plants & Tech',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, colorScheme.secondary],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.eco, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang di Delcom!',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aplikasi ini dirancang untuk memudahkan Anda dalam mengelola data tanaman herbal dan komponen hardware komputer dalam satu tempat.',
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  _buildFeatureCard(
                    context,
                    'Katalog Tanaman',
                    'Temukan berbagai informasi tentang tanaman herbal, manfaat, dan efek sampingnya.',
                    Icons.nature_outlined,
                    colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureCard(
                    context,
                    'Komponen Hardware',
                    'Kelola daftar perangkat keras komputer, spesifikasi, dan harga terbaru.',
                    Icons.computer_outlined,
                    colorScheme.secondary,
                  ),
                  const SizedBox(height: 48),
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'Versi 1.0.0 • Dikembangkan oleh IFS23001',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, String title, String desc, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withOpacity(0.2)),
      ),
      color: color.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(color: Colors.black54, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
