// lib/features/hardware/hardware_edit_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/plant_provider.dart';
import '../../data/models/plant_model.dart';
import '../../core/constants/api_constants.dart';

class HardwareEditScreen extends StatefulWidget {
  final String id;
  const HardwareEditScreen({super.key, required this.id});

  @override
  State<HardwareEditScreen> createState() => _HardwareEditScreenState();
}

class _HardwareEditScreenState extends State<HardwareEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _deskripsiController;
  late TextEditingController _hargaController;
  late TextEditingController _pengaruhController;
  XFile? _pickedFile;
  bool _isSaving = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _deskripsiController = TextEditingController();
    _hargaController = TextEditingController();
    _pengaruhController = TextEditingController();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _hargaController.dispose();
    _pengaruhController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, provider, child) {
        final hw = provider.selectedPlantPc;
        if (hw == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        if (!_isInitialized) {
          _namaController.text = hw.nama;
          _deskripsiController.text = hw.deskripsi;
          _hargaController.text = hw.harga;
          _pengaruhController.text = hw.pengaruh;
          _isInitialized = true;
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Ubah Data', style: TextStyle(color: Colors.black87)),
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
                    onTap: () async {
                      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (picked != null) setState(() => _pickedFile = picked);
                    },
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
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    '${ApiConstants.baseUrl}${ApiConstants.plantspcImage(hw.id!)}',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Icon(Icons.image, size: 50, color: Colors.white),
                                    ),
                                  ),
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
            onPressed: _isSaving ? null : () => _save(hw.id!),
            backgroundColor: const Color(0xFF1E4198),
            child: _isSaving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.save, color: Colors.white),
          ),
        );
      },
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

  Future<void> _save(String id) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final hw = PlantPcModel(
      nama: _namaController.text,
      deskripsi: _deskripsiController.text,
      harga: _hargaController.text,
      pengaruh: _pengaruhController.text,
      pathGambar: '',
    );
    final success = await context.read<PlantProvider>().updatePlantPc(id, hw, _pickedFile);
    if (success && mounted) {
      context.pop();
    }
    setState(() => _isSaving = false);
  }
}
