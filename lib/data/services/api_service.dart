// lib/data/services/api_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/plant_model.dart';
import '../models/api_response_model.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio) {
    _dio.options.baseUrl = ApiConstants.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 15);
    _dio.options.headers['Accept'] = 'application/json';

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException e, handler) {
        String report = "--- DEVELOPER ERROR REPORT ---\n";
        report += "PLATFORM: ${kIsWeb ? 'Chrome (Web)' : 'Mobile/Emulator'}\n";
        report += "ENDPOINT: ${e.requestOptions.method} ${e.requestOptions.uri}\n";
        report += "ERROR_TYPE: ${e.type}\n";
        
        if (e.response != null) {
          report += "STATUS_CODE: ${e.response?.statusCode}\n";
          report += "SERVER_RESPONSE: ${e.response?.data}\n";
        }

        String userMessage = "Gagal terhubung ke server";
        
        if (e.type == DioExceptionType.connectionTimeout) {
          userMessage = "Koneksi Timeout (15s). Server mungkin mati.";
        } else if (e.type == DioExceptionType.badResponse) {
          final data = e.response?.data;
          if (data is Map) {
            if (data['message'] == 'Data yang dikirimkan tidak valid!' && data['data'] != null) {
              userMessage = "${data['message']} Detail: ${data['data']}";
            } else {
              userMessage = data['message'] ?? userMessage;
            }
          } else {
            userMessage = "Server Error (${e.response?.statusCode})";
          }
        } else if (kIsWeb && e.error.toString().contains('TypeError: Failed to fetch')) {
          userMessage = "CORS Error atau Server Mati.";
        }

        report += "FINAL_MESSAGE: $userMessage\n";
        report += "------------------------------";

        return handler.next(DioException(
          requestOptions: e.requestOptions,
          response: e.response,
          type: e.type,
          error: report, 
          message: userMessage,
        ));
      },
    ));
  }

  Future<MultipartFile?> _createMultipartFile(dynamic fileSource) async {
    if (fileSource == null) return null;
    if (kIsWeb) {
      return MultipartFile.fromBytes(fileSource['bytes'], filename: fileSource['name']);
    } else {
      if (fileSource is File) {
        return await MultipartFile.fromFile(fileSource.path);
      } else if (fileSource is String) {
        return await MultipartFile.fromFile(fileSource);
      }
    }
    return null;
  }

  // --- Profile ---
  Future<ApiResponse<Map<String, dynamic>>> getProfile() async {
    final response = await _dio.get(ApiConstants.profile);
    return ApiResponse.fromJson(response.data, (json) => json as Map<String, dynamic>);
  }

  Future<List<int>> getProfilePhoto() async {
    final response = await _dio.get(ApiConstants.profilePhoto, options: Options(responseType: ResponseType.bytes));
    return response.data as List<int>;
  }

  // --- Plants (Standard) ---
  Future<ApiResponse<Map<String, List<PlantModel>>>> getPlants({String? search}) async {
    final response = await _dio.get(ApiConstants.plants, queryParameters: search != null ? {'search': search} : null);
    return ApiResponse.fromJson(response.data, (data) {
      List? rawList;
      if (data is Map) rawList = data['plants'] as List?;
      final list = rawList?.map((e) => PlantModel.fromJson(e)).toList() ?? [];
      return {'plants': list};
    });
  }

  Future<ApiResponse<Map<String, PlantModel>>> getPlantById(String id) async {
    final response = await _dio.get(ApiConstants.plantById(id));
    return ApiResponse.fromJson(response.data, (data) {
      if (data is Map<String, dynamic>) {
        final plantData = data['plant'] ?? data;
        return {'plant': PlantModel.fromJson(plantData)};
      }
      throw Exception("Format data tidak valid");
    });
  }

  Future<ApiResponse<Map<String, String>>> createPlant({
    required String nama,
    required String deskripsi,
    required String manfaat,
    required String efekSamping,
    dynamic fileSource,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': manfaat,      
      'pengaruh': efekSamping, 
      if (fileSource != null) 'file': await _createMultipartFile(fileSource),
    });
    final response = await _dio.post(
      ApiConstants.plants, 
      data: formData,
      onSendProgress: onProgress,
    );
    return ApiResponse.fromJson(response.data, (json) => Map<String, String>.from(json as Map));
  }

  Future<ApiResponse<void>> updatePlant({
    required String id,
    required String nama,
    required String deskripsi,
    required String manfaat,
    required String efekSamping,
    dynamic fileSource,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': manfaat,      
      'pengaruh': efekSamping, 
      if (fileSource != null) 'file': await _createMultipartFile(fileSource),
    });
    final response = await _dio.put(
      ApiConstants.plantById(id), 
      data: formData,
      onSendProgress: onProgress,
    );
    return ApiResponse.fromJson(response.data is Map ? response.data : {'status': 'success', 'message': 'Berhasil'}, (json) => null);
  }

  Future<ApiResponse<void>> deletePlant(String id) async {
    final response = await _dio.delete(ApiConstants.plantById(id));
    return ApiResponse.fromJson(response.data is Map ? response.data : {'status': 'success', 'message': 'Berhasil'}, (json) => null);
  }

  // --- Plantspc (Hardware) ---
  Future<ApiResponse<Map<String, List<PlantPcModel>>>> getPlantsPc({String? search}) async {
    final response = await _dio.get(ApiConstants.plantspc, queryParameters: search != null ? {'search': search} : null);
    return ApiResponse.fromJson(response.data, (data) {
      List? rawList;
      if (data is List) {
        rawList = data;
      } else if (data is Map) {
        rawList = (data['plantspc'] ?? data['plants'] ?? data['data']) as List?;
      }
      final list = rawList?.map((e) => PlantPcModel.fromJson(e)).toList() ?? [];
      return {'plantspc': list};
    });
  }

  Future<ApiResponse<Map<String, PlantPcModel>>> getPlantPcById(String id) async {
    final response = await _dio.get(ApiConstants.plantspcById(id));
    return ApiResponse.fromJson(response.data, (data) {
      if (data is Map<String, dynamic>) {
        final pcData = data['plantpc'] ?? data['plant'] ?? data;
        return {'plantpc': PlantPcModel.fromJson(pcData)};
      }
      throw Exception("Format data tidak valid");
    });
  }

  Future<ApiResponse<Map<String, String>>> createPlantPc({
    required String nama,
    required String deskripsi,
    required String harga,
    required String pengaruh,
    dynamic fileSource,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': harga,
      'pengaruh': pengaruh,
      if (fileSource != null) 'file': await _createMultipartFile(fileSource),
    });
    final response = await _dio.post(
      ApiConstants.plantspc, 
      data: formData,
      onSendProgress: onProgress,
    );
    return ApiResponse.fromJson(response.data, (json) => Map<String, String>.from(json as Map));
  }

  Future<ApiResponse<void>> updatePlantPc({
    required String id,
    required String nama,
    required String deskripsi,
    required String harga,
    required String pengaruh,
    dynamic fileSource,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': harga,
      'pengaruh': pengaruh,
      if (fileSource != null) 'file': await _createMultipartFile(fileSource),
    });
    final response = await _dio.put(
      ApiConstants.plantspcById(id), 
      data: formData,
      onSendProgress: onProgress,
    );
    return ApiResponse.fromJson(response.data is Map ? response.data : {'status': 'success', 'message': 'Berhasil'}, (json) => null);
  }

  Future<ApiResponse<void>> deletePlantPc(String id) async {
    final response = await _dio.delete(ApiConstants.plantspcById(id));
    return ApiResponse.fromJson(response.data is Map ? response.data : {'status': 'success', 'message': 'Berhasil'}, (json) => null);
  }
}
