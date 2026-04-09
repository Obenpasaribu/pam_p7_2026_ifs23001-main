// lib/features/plants/plants_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../core/constants/api_constants.dart';

class PlantsDetailScreen extends StatefulWidget {
  final String plantId;
  const PlantsDetailScreen({super.key, required this.plantId});

  @override
  State<PlantsDetailScreen> createState() => _PlantsDetailScreenState();
}

class _PlantsDetailScreenState extends State<PlantsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlantProvider>().fetchPlantById(widget.plantId);
    });
  }

  void _showDeleteConfirmation() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Hapus Tanaman?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Data yang dihapus tidak dapat dikembalikan.'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  onPressed: () async {
                    final success = await context.read<PlantProvider>().deletePlant(widget.plantId);
                    if (success && mounted) {
                      Navigator.pop(context);
                      context.pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Berhasil dihapus')),
                      );
                    }
                  },
                  child: const Text('Hapus'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, provider, child) {
        if (provider.status == PlantStatus.loading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final plant = provider.selectedPlant;
        if (plant == null) return const Scaffold(body: Center(child: Text('Data tidak ditemukan')));

        return Scaffold(
          appBar: AppBar(
            title: Text(plant.nama),
            actions: [
              IconButton(icon: const Icon(Icons.edit), onPressed: () => context.push('/plants/${plant.id}/edit')),
              IconButton(icon: const Icon(Icons.delete), onPressed: _showDeleteConfirmation),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.network(
                    '${ApiConstants.baseUrl}${ApiConstants.plantImage(plant.id!)}',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.eco, size: 100),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        Text(plant.deskripsi),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Manfaat', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        Text(plant.manfaat),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Efek Samping', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        Text(plant.efekSamping),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
