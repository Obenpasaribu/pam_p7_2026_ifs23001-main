// lib/core/constants/api_constants.dart
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  ApiConstants._();

  // URL yang diminta user (HTTPS)
  static const String baseUrl = 'https://pam-2026-p4-ifs23001-be.ifs23001.fun:8080';

  // Profile
  static const String profile = '/profile';
  static const String profilePhoto = '/profile/photo';

  // Plants
  static const String plants = '/plants';
  static String plantById(String id) => '/plants/$id';
  static String plantImage(String id) => '/plants/$id/image';

  // Plantspc
  static const String plantspc = '/plantspc';
  static String plantspcById(String id) => '/plantspc/$id';
  static String plantspcImage(String id) => '/plantspc/$id/image';
}
