// lib/data/services/plant_service.dart

import 'package:dio/dio.dart';
import '../models/api_response_model.dart';
import 'api_service.dart';

class PlantService {
  final ApiService _apiService;

  PlantService() : _apiService = ApiService(Dio());

  // File ini disesuaikan agar tidak menyebabkan error kompilasi,
  // namun sebaiknya gunakan ApiService langsung di Provider.
}
