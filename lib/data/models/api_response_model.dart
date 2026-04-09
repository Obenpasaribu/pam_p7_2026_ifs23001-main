// lib/data/models/api_response_model.dart

class ApiResponse<T> {
  final String status;
  final String message;
  final T? data;

  ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  // Getter success agar selaras dengan kode di Provider
  bool get success => status == 'success';

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) {
    return ApiResponse<T>(
      status: json['status'] ?? 'fail',
      message: json['message'] ?? 'Terjadi kesalahan',
      data: (json['status'] == 'success' && json['data'] != null)
          ? fromJsonT(json['data'])
          : null,
    );
  }
}
