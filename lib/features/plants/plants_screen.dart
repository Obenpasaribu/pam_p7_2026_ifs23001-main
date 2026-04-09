// lib/features/plants/plants_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../data/models/plant_model.dart';
import '../../core/constants/api_constants.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlantProvider>().fetchPlants();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delcom Plants'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari tanaman...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
              ),
              onChanged: (value) {
                context.read<PlantProvider>().fetchPlants(search: value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<PlantProvider>(
        builder: (context, provider, child) {
          if (provider.status == PlantStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.status == PlantStatus.error) {
            return Center(child: Text(provider.errorMessage));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.plants.length,
            itemBuilder: (context, index) {
              final plant = provider.plants[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      '${ApiConstants.baseUrl}${ApiConstants.plantImage(plant.id!)}',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.eco),
                    ),
                  ),
                  title: Text(plant.nama),
                  subtitle: Text(plant.deskripsi, maxLines: 2),
                  onTap: () => context.push('/plants/${plant.id}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/plants/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
