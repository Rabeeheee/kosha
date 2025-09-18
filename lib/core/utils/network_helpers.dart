import 'package:dio/dio.dart';

class NetworkUtils {
  static String getErrorMessage(DioException e) {
    if (e.response != null) {
      return e.response?.data['message'] ?? 'Something went wrong';
    }
    return 'Please check your internet connection';
  }
}
