import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiInterceptor extends Interceptor {
  final FlutterSecureStorage secureStorage;
  final Dio dio; // inject the same Dio used app-wide

  ApiInterceptor(this.secureStorage, this.dio);

  bool _isRefreshing = false;
  final List<PendingRequest> _queue = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final token = await secureStorage.read(key: 'access_token');

      // Always attach if we have a token (don’t rely on a placeholder header)
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (e) {
      handler.next(options); // don't block the request if storage fails
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // If unauthorized, try to refresh once
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      // Queue the failed request while we refresh
      final completer = Completer<Response<dynamic>>();
      _queue.add(PendingRequest(requestOptions, completer));

      if (!_isRefreshing) {
        _isRefreshing = true;
        try {
          final newTokens = await _refreshTokens();

          if (newTokens != null) {
            // Re-run all queued requests with the new access token
            for (final pending in _queue) {
              try {
                final cloned = await _cloneOptionsWithNewToken(pending.options, newTokens.access);
                final resp = await dio.fetch(cloned);
                pending.completer.complete(resp);
              } catch (e) {
                pending.completer.completeError(e);
              }
            }
          } else {
            // Refresh failed: fail all queued ones
            for (final pending in _queue) {
              pending.completer.completeError(
                DioException(requestOptions: pending.options, error: 'Refresh token failed', type: DioExceptionType.badResponse)
              );
            }
          }
        } catch (e) {
          for (final pending in _queue) {
            pending.completer.completeError(e);
          }
        } finally {
          _queue.clear();
          _isRefreshing = false;
        }
      }

      // Return the future result for this failed request
      try {
        final result = await completer.future;
        return handler.resolve(result);
      } catch (e) {
        return handler.reject(
          e is DioException ? e : DioException(requestOptions: requestOptions, error: e),
        );
      }
    }

    // Non-401 errors continue as-is
    handler.next(err);
  }

  Future<_TokenPair?> _refreshTokens() async {
    try {
      final refreshToken = await secureStorage.read(key: 'refresh_token');
      if (refreshToken == null || refreshToken.isEmpty) return null;

      // Use the SAME dio baseUrl; avoid a brand new bare Dio
      final resp = await dio.post(
        'refresh_token',
        data: {'refresh': refreshToken},
        options: Options(
          headers: {'Authorization': null}, // ensure no stale header interferes
        ),
      );

      // Support both shapes: {access, refresh} OR {access_token, refresh_token}
      final data = resp.data as Map<String, dynamic>;
      final access = (data['access'] ?? data['access_token']) as String?;
      final refresh = (data['refresh'] ?? data['refresh_token']) as String?;

      if (access == null || refresh == null) return null;

      await secureStorage.write(key: 'access_token', value: access);
      await secureStorage.write(key: 'refresh_token', value: refresh);
      return _TokenPair(access, refresh);
    } catch (_) {
      // Clear tokens on refresh failure to force logout next flow if needed
      await secureStorage.delete(key: 'access_token');
      await secureStorage.delete(key: 'refresh_token');
      return null;
    }
  }

  Future<RequestOptions> _cloneOptionsWithNewToken(RequestOptions old, String access) async {
    final newHeaders = Map<String, dynamic>.from(old.headers);
    newHeaders['Authorization'] = 'Bearer $access';

    return old.copyWith(
      headers: newHeaders,
      // Keep method/path/data/query unchanged
    );
  }
}

class PendingRequest {
  final RequestOptions options;
  final Completer<Response<dynamic>> completer;
  PendingRequest(this.options, this.completer);
}

class _TokenPair {
  final String access;
  final String refresh;
  _TokenPair(this.access, this.refresh);
}
