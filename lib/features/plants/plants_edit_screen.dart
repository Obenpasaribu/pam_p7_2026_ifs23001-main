// lib/features/plants/plants_edit_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../data/models/plant_model.dart';
import '../../core/constants/api_constants.dart';

class PlantsEditScreen extends StatefulWidget {
  final String plantId;
  const PlantsEditScreen({super.key, required this.plantId});

  @override
  State<PlantsEditScreen> createState() => _PlantsEditScreenState();
}

class _PlantsEditScreenState extends State<PlantsEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _deskripsiController;
  late TextEditingController _manfaatController;
  late TextEditingController _efekSampingController;
  XFile? _pickedFile;
  bool _isSaving = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _deskripsiController = TextEditingController();
    _manfaatController = TextEditingController();
    _efekSampingController = TextEditingController();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _manfaatController.dispose();
    _efekSampingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, provider, child) {
        final plant = provider.selectedPlant;
        if (plant == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        if (!_isInitialized) {
          _namaController.text = plant.nama;
          _deskripsiController.text = plant.deskripsi;
          _manfaatController.text = plant.manfaat;
          _efekSampingController.text = plant.efekSamping;
          _isInitialized = true;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Tanaman')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (picked != null) setState(() => _pickedFile = picked);
                    },
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _pickedFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb
                                  ? Image.network(_pickedFile!.path, fit: BoxFit.cover)
                                  : Image.file(File(_pickedFile!.path), fit: BoxFit.cover),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                '${ApiConstants.baseUrl}${ApiConstants.plantImage(plant.id!)}',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.add_a_photo, size: 40),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildField(_namaController, 'Nama Tanaman', Icons.eco),
                  _buildField(_deskripsiController, 'Deskripsi', Icons.description, maxLines: 3),
                  _buildField(_manfaatController, 'Manfaat', Icons.favorite, maxLines: 3),
                  _buildField(_efekSampingController, 'Efek Samping', Icons.warning, maxLines: 3),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving ? null : () => _save(plant.id!),
                      child: _isSaving ? const CircularProgressIndicator() : const Text('Simpan Perubahan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
      ),
    );
  }

  Future<void> _save(String id) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final plant = PlantModel(
      nama: _namaController.text,
      deskripsi: _deskripsiController.text,
      manfaat: _manfaatController.text,
      efekSamping: _efekSampingController.text,
      pathGambar: '',
    );
    final success = await context.read<PlantProvider>().updatePlant(id, plant, _pickedFile);
    if (success && mounted) {
      context.pop();
    }
    setState(() => _isSaving = false);
  }
}
