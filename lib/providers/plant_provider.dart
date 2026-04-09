// lib/providers/plant_provider.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../data/models/plant_model.dart';
import '../data/services/api_service.dart';
import '../core/constants/api_constants.dart';

enum PlantStatus { initial, loading, success, error }

class PlantProvider extends ChangeNotifier {
  late final ApiService _apiService;

  PlantProvider() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));
    _apiService = ApiService(dio);
  }

  PlantStatus _status = PlantStatus.initial;
  List<PlantModel> _plants = [];
  List<PlantPcModel> _plantsPc = [];
  PlantModel? _selectedPlant;
  PlantPcModel? _selectedPlantPc;
  Map<String, dynamic>? _userProfile;
  String _errorMessage = '';
  double _uploadProgress = 0;

  PlantStatus get status => _status;
  List<PlantModel> get plants => _plants;
  List<PlantPcModel> get plantsPc => _plantsPc;
  PlantModel? get selectedPlant => _selectedPlant;
  PlantPcModel? get selectedPlantPc => _selectedPlantPc;
  Map<String, dynamic>? get userProfile => _userProfile;
  String get errorMessage => _errorMessage;
  double get uploadProgress => _uploadProgress;

  Future<dynamic> _prepareFileSource(XFile? xFile) async {
    if (xFile == null) return null;
    if (kIsWeb) {
      return {
        'bytes': await xFile.readAsBytes(),
        'name': xFile.name,
      };
    } else {
      return File(xFile.path);
    }
  }

  // --- Profile ---

  Future<void> fetchProfile() async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.getProfile();
      if (response.success) {
        _userProfile = response.data;
        _status = PlantStatus.success;
      } else {
        _errorMessage = response.message;
        _status = PlantStatus.error;
      }
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Koneksi Gagal") : e.toString();
      _status = PlantStatus.error;
    }
    notifyListeners();
  }

  // --- Plants ---

  Future<void> fetchPlants({String? search}) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.getPlants(search: search);
      if (response.success) {
        _plants = response.data?['plants'] ?? [];
        _status = PlantStatus.success;
      } else {
        _errorMessage = response.message;
        _status = PlantStatus.error;
      }
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Koneksi Gagal") : e.toString();
      _status = PlantStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchPlantById(String id) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.getPlantById(id);
      if (response.success) {
        _selectedPlant = response.data?['plant'];
        _status = PlantStatus.success;
      } else {
        _errorMessage = response.message;
        _status = PlantStatus.error;
      }
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Koneksi Gagal") : e.toString();
      _status = PlantStatus.error;
    }
    notifyListeners();
  }

  Future<bool> createPlant(PlantModel plant, XFile? xFile) async {
    _status = PlantStatus.loading;
    _uploadProgress = 0;
    notifyListeners();
    try {
      final fileSource = await _prepareFileSource(xFile);
      final response = await _apiService.createPlant(
        nama: plant.nama,
        deskripsi: plant.deskripsi,
        manfaat: plant.manfaat,
        efekSamping: plant.efekSamping,
        fileSource: fileSource,
        onProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );
      if (response.success) {
        await fetchPlants();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Gagal Tambah") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> updatePlant(String id, PlantModel plant, XFile? xFile) async {
    _status = PlantStatus.loading;
    _uploadProgress = 0;
    notifyListeners();
    try {
      final fileSource = await _prepareFileSource(xFile);
      final response = await _apiService.updatePlant(
        id: id,
        nama: plant.nama,
        deskripsi: plant.deskripsi,
        manfaat: plant.manfaat,
        efekSamping: plant.efekSamping,
        fileSource: fileSource,
        onProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );
      if (response.success) {
        await fetchPlantById(id);
        await fetchPlants();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Gagal Update") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> deletePlant(String id) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.deletePlant(id);
      if (response.success) {
        await fetchPlants();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Gagal Hapus") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }

  // --- Plantspc (Hardware) ---

  Future<void> fetchPlantsPc({String? search}) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.getPlantsPc(search: search);
      if (response.success) {
        _plantsPc = response.data?['plantspc'] ?? [];
        _status = PlantStatus.success;
      } else {
        _errorMessage = response.message;
        _status = PlantStatus.error;
      }
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Koneksi Gagal") : e.toString();
      _status = PlantStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchPlantPcById(String id) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.getPlantPcById(id);
      if (response.success) {
        _selectedPlantPc = response.data?['plantpc'];
        _status = PlantStatus.success;
      } else {
        _errorMessage = response.message;
        _status = PlantStatus.error;
      }
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Koneksi Gagal") : e.toString();
      _status = PlantStatus.error;
    }
    notifyListeners();
  }

  Future<bool> createPlantPc(PlantPcModel plantPc, XFile? xFile) async {
    _status = PlantStatus.loading;
    _uploadProgress = 0;
    notifyListeners();
    try {
      final fileSource = await _prepareFileSource(xFile);
      final response = await _apiService.createPlantPc(
        nama: plantPc.nama,
        deskripsi: plantPc.deskripsi,
        harga: plantPc.harga,
        pengaruh: plantPc.pengaruh,
        fileSource: fileSource,
        onProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );
      if (response.success) {
        await fetchPlantsPc();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.error?.toString() ?? e.message ?? "Gagal Tambah") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> updatePlantPc(String id, PlantPcModel plantPc, XFile? xFile) async {
    _status = PlantStatus.loading;
    _uploadProgress = 0;
    notifyListeners();
    try {
      final fileSource = await _prepareFileSource(xFile);
      final response = await _apiService.updatePlantPc(
        id: id,
        nama: plantPc.nama,
        deskripsi: plantPc.deskripsi,
        harga: plantPc.harga,
        pengaruh: plantPc.pengaruh,
        fileSource: fileSource,
        onProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );
      if (response.success) {
        await fetchPlantPcById(id);
        await fetchPlantsPc();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.error?.toString() ?? e.message ?? "Gagal Update") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> deletePlantPc(String id) async {
    _status = PlantStatus.loading;
    notifyListeners();
    try {
      final response = await _apiService.deletePlantPc(id);
      if (response.success) {
        await fetchPlantsPc();
        return true;
      }
      _errorMessage = response.message;
    } catch (e) {
      _errorMessage = e is DioException ? (e.message ?? "Gagal Hapus") : e.toString();
    }
    _status = PlantStatus.error;
    notifyListeners();
    return false;
  }
}
