import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kosha/data/services/api_services.dart';

class AuthRepository {
  final ApiService _apiService;
  final FlutterSecureStorage _secureStorage;

  AuthRepository(this._apiService, this._secureStorage);

  Future<bool> isLoggedIn() async {
    try {
      final token = await _secureStorage.read(key: 'access_token');
      print('Checking login status - Token exists: ${token != null}'); // Debug log
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('Error checking login status: $e');
      return false;
    }
  }

  Future<void> sendOtp(String mobile) async {
    try {
      // Validate mobile number format before sending
      final cleanMobile = mobile.replaceAll(RegExp(r'[^\d]'), ''); // Remove non-digits
      
      if (cleanMobile.length != 10) {
        throw Exception('Please enter a valid 10-digit mobile number');
      }
      
      print('Sending OTP to cleaned mobile: $cleanMobile'); // Debug log
      await _apiService.sendOtp(cleanMobile);
    } catch (e) {
      print('Send OTP error in repository: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String mobile, String otp) async {
    try {
      // Clean and validate inputs
      final cleanMobile = mobile.replaceAll(RegExp(r'[^\d]'), ''); // Remove non-digits
      final cleanOtp = otp.replaceAll(RegExp(r'[^\d]'), ''); // Remove non-digits
      
      if (cleanMobile.length != 10) {
        throw Exception('Invalid mobile number format');
      }
      
      if (cleanOtp.isEmpty || cleanOtp.length < 4) {
        throw Exception('Please enter a valid OTP');
      }
      
      print('Verifying OTP - Mobile: $cleanMobile, OTP: $cleanOtp'); // Debug log
      
      final response = await _apiService.verifyOtp(cleanMobile, cleanOtp);
      
      print('Verify OTP response: $response'); // Debug log
      
      // Check if response contains token information
      if (response['token'] != null) {
        final tokenData = response['token'];
        if (tokenData['access_token'] != null && tokenData['refresh_token'] != null) {
          await _secureStorage.write(key: 'access_token', value: tokenData['access_token']);
          await _secureStorage.write(key: 'refresh_token', value: tokenData['refresh_token']);
          print('Tokens saved successfully'); // Debug log
        } else {
          print('Warning: Token data incomplete - ${tokenData}'); // Debug log
        }
      } else {
        print('Warning: No token in response - ${response}'); // Debug log
      }
      
      return response;
    } catch (e) {
      print('Verify OTP error in repository: $e');
      rethrow;
    }
  }

  

  Future<void> logout() async {
    try {
      final refreshToken = await _secureStorage.read(key: 'refresh_token');
      if (refreshToken != null && refreshToken.isNotEmpty) {
        print('Logging out with refresh token'); // Debug log
        await _apiService.logout(refreshToken);
      } else {
        print('No refresh token found, clearing local storage only'); // Debug log
        await _secureStorage.delete(key: 'access_token');
        await _secureStorage.delete(key: 'refresh_token');
      }
    } catch (e) {
      print('Logout error in repository: $e');
      // Even if API logout fails, clear local tokens
      await _secureStorage.delete(key: 'access_token');
      await _secureStorage.delete(key: 'refresh_token');
      rethrow;
    }
  }

  // Helper method to clear all stored data
  Future<void> clearAllData() async {
    try {
      await _secureStorage.deleteAll();
      print('All secure storage data cleared'); // Debug log
    } catch (e) {
      print('Error clearing storage: $e');
    }
  }

  // Helper method to check token validity
  Future<bool> isTokenValid() async {
    try {
      final token = await _secureStorage.read(key: 'access_token');
      if (token == null || token.isEmpty) {
        return false;
      }
      
      // Try to get user info to validate token
      // await getUserInfo();
      return true;
    } catch (e) {
      print('Token validation failed: $e');
      return false;
    }
  }
}