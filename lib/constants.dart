// amenities_supplier/constants.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

const String baseUrl = "http://localhost:8877/api";

class AppColors {
  static const Color bluePrimary = Color(0xFF1E88E5); // Vibrant professional blue
  static const Color blueSecondary = Color(0xFF64B5F6); // Lighter blue for gradients
  static const Color lightBackground = Color(0xFFF5F7FA); // Soft off-white
  static const Color darkBackground = Color(0xFF121212); // Dark gray for dark mode
  static const Color lightSurface = Color(0xFFFFFFFF); // White for cards
  static const Color darkSurface = Color(0xFF1E1E1E); // Darker gray for cards
  static const Color lightError = Color(0xFFE57373); // Soft red for errors
  static const Color darkError = Color(0xFFEF5350); // Brighter red for dark mode
  static const Color grey = Color(0xFF78909C); // Neutral gray
  static const Color lightOnPrimary = Colors.black; // Black text for light theme
  static const Color darkOnPrimary = Color(0xFFE0E0E0); // Light gray for dark theme
  static const Color green = Color(0xFF4CAF50); // Green for success
}

class ApiClient {
  final Dio _dio;

  ApiClient() : _dio = Dio() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  Future<dynamic> post(
    String path,
    dynamic data, {
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        options: Options(headers: headers),
      );
      return response.data;
    } on DioException catch (error) {
      throw error.response?.data ?? error.message;
    }
  }


}