// lib/data/services/plant_repository.dart

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/plant_model.dart';
import '../models/api_response_model.dart';
import 'api_service.dart';
import 'package:dio/dio.dart';

class PlantRepository {
  final ApiService _apiService;

  PlantRepository() : _apiService = ApiService(Dio());

  Future<ApiResponse<List<PlantModel>>> getPlants({String? search}) async {
    try {
      final response = await _apiService.getPlants(search: search);
      return ApiResponse(
        status: response.status,
        message: response.message,
        data: response.data?['plants'],
      );
    } catch (e) {
      return ApiResponse(status: 'error', message: e.toString());
    }
  }

  Future<ApiResponse<void>> deletePlant(String id) async {
    try {
      return await _apiService.deletePlant(id);
    } catch (e) {
      return ApiResponse(status: 'error', message: e.toString());
    }
  }
}
