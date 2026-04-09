// lib/features/hardware/hardware_add_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../data/models/plant_model.dart';

class HardwareAddScreen extends StatefulWidget {
  const HardwareAddScreen({super.key});

  @override
  State<HardwareAddScreen> createState() => _HardwareAddScreenState();
}

class _HardwareAddScreenState extends State<HardwareAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _hargaController = TextEditingController();
  final _pengaruhController = TextEditingController();
  XFile? _pickedFile;
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _pickedFile = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Tambah Data PC', style: TextStyle(color: Colors.black87)),
        backgroundColor: const Color(0xFFE3EDFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Column(
                  children: [
                    Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EDFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _pickedFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb
                                  ? Image.network(_pickedFile!.path, fit: BoxFit.cover)
                                  : Image.file(File(_pickedFile!.path), fit: BoxFit.cover),
                            )
                          : const Center(
                              child: Icon(Icons.image, size: 50, color: Colors.white),
                            ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Tap untuk mengganti gambar', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildField(_namaController, 'Nama'),
              _buildField(_deskripsiController, 'Deskripsi', maxLines: 4),
              _buildField(_hargaController, 'Harga', maxLines: 4),
              _buildField(_pengaruhController, 'Pengaruh', maxLines: 4),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isSaving ? null : _save,
        backgroundColor: const Color(0xFF1E4198),
        child: _isSaving
          ? const CircularProgressIndicator(color: Colors.white)
          : const Icon(Icons.save, color: Colors.white),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF1E4198)),
          alignLabelWithHint: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF1E4198)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF1E4198)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF1E4198), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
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
    final hw = PlantPcModel(
      nama: _namaController.text,
      deskripsi: _deskripsiController.text,
      harga: _hargaController.text,
      pengaruh: _pengaruhController.text,
      pathGambar: '',
    );
    final success = await context.read<PlantProvider>().createPlantPc(hw, _pickedFile);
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
