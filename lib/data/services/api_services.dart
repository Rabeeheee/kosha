// data/services/api_services.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kosha/core/constants/app_urls.dart';
import 'package:kosha/core/utils/api_interceptors.dart';

class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  ApiService(this._dio, this._secureStorage) {
    _dio.interceptors.add(ApiInterceptor(_secureStorage, _dio));
    _dio.interceptors.add(LogInterceptor(
      requestBody: true, responseBody: true, error: true, requestHeader: true, responseHeader: false,
    ));
  }

  Future<void> sendOtp(String mobile) async {
    try {
      final response = await _dio.post(
        AppUrls.sendOtp,
        data: {'mobile': mobile.trim()},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      if (response.statusCode != 200) throw Exception('Failed to send OTP');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String mobile, String otp) async {
    if (kDebugMode && mobile == '9999999999' && otp == '1234') {
      return {
        'is_registered': true,
        'token': {'access_token': 'dummy_access', 'refresh_token': 'dummy_refresh'}
      };
    }
    try {
      final resp = await _dio.post(
        AppUrls.verifyOtp,
        data: {'mobile': mobile, 'otp': otp},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      final data = resp.data;
      if (data is! Map<String, dynamic>) throw Exception('Invalid server response');
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post(
        AppUrls.logout,
        data: {'refresh': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } catch (_) {
      // best effort
    } finally {
      await _secureStorage.delete(key: 'access_token');
      await _secureStorage.delete(key: 'refresh_token');
    }
  }

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return Exception('Connection timeout. Please check your internet connection.');
        case DioExceptionType.badResponse:
          if (status == 400) return Exception('${_extractMsg(data) ?? 'Invalid request'}');
          if (status == 401) return Exception('Authentication failed. Please try again.');
          if (status == 404) return Exception('Service not found. Please try again later.');
          if (status == 429) return Exception('Too many requests. Please wait before trying again.');
          if (status == 500) return Exception('Server error. Please try again later.');
          return Exception('Server error ($status). Please try again.');
        case DioExceptionType.cancel:
          return Exception('Request was cancelled');
        case DioExceptionType.unknown:
        default:
          return Exception('Network error. Please check your connection.');
      }
    }
    return Exception('Unexpected error: $error');
  }

  String? _extractMsg(dynamic data) {
    if (data is Map<String, dynamic>) {
      return (data['message'] ?? data['error'] ?? data['detail'])?.toString();
    }
    return null;
  }
}
