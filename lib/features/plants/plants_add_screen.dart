// lib/features/plants/plants_add_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../data/models/plant_model.dart';

class PlantsAddScreen extends StatefulWidget {
  const PlantsAddScreen({super.key});

  @override
  State<PlantsAddScreen> createState() => _PlantsAddScreenState();
}

class _PlantsAddScreenState extends State<PlantsAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _manfaatController = TextEditingController();
  final _efekSampingController = TextEditingController();
  XFile? _pickedFile;
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _pickedFile = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tanaman')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _pickedFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: kIsWeb
                            ? Image.network(_pickedFile!.path, fit: BoxFit.cover)
                            : Image.file(File(_pickedFile!.path), fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.add_a_photo, size: 40), Text('Pilih Gambar')],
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
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving ? const CircularProgressIndicator() : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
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
          filled: true,
          fillColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
        ),
        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _pickedFile == null) {
      if (_pickedFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih gambar terlebih dahulu')));
      }
      return;
    }
    setState(() => _isSaving = true);
    final plant = PlantModel(
      nama: _namaController.text,
      deskripsi: _deskripsiController.text,
      manfaat: _manfaatController.text,
      efekSamping: _efekSampingController.text,
      pathGambar: '',
    );

    final success = await context.read<PlantProvider>().createPlant(plant, _pickedFile);
    if (success && mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil disimpan')));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<PlantProvider>().errorMessage), backgroundColor: Colors.red),
      );
    }
    setState(() => _isSaving = false);
  }
}
