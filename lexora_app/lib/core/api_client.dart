import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'app_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => message;
}

class ApiClient {
  static const _tokenKey = 'lexora_jwt_token';
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static final ApiClient instance = ApiClient._internal();

  late final Dio dio;
  String? _cachedToken;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 45),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = AppConfig.baseUrl;
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) {
          handler.next(err);
        },
      ),
    );
  }

  Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    _cachedToken = await _storage.read(key: _tokenKey);
    return _cachedToken;
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    await _storage.delete(key: _tokenKey);
  }

  ApiException parseError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return ApiException(
          data['message'].toString(),
          statusCode: error.response?.statusCode,
          code: data['code']?.toString(),
        );
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.receiveTimeout) {
        return ApiException(
          'We couldn’t reach Lexora (${AppConfig.baseUrl}). Check your internet connection or server address.',
          code: 'NETWORK_ERROR',
        );
      }
      return ApiException(
        error.message ?? 'Request failed. Please try again.',
        statusCode: error.response?.statusCode,
      );
    }
    return ApiException(error.toString());
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    try {
      final res = await dio.get(path);
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<Map<String, dynamic>> postJson(String path, [Map<String, dynamic>? body]) async {
    try {
      final res = await dio.post(path, data: body ?? {});
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<Map<String, dynamic>> putJson(String path, [Map<String, dynamic>? body]) async {
    try {
      final res = await dio.put(path, data: body ?? {});
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    try {
      final res = await dio.delete(path);
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<Map<String, dynamic>> uploadFile({
    required String path,
    required String filePath,
    required String fileName,
    String fieldName = 'file',
    Map<String, dynamic>? fields,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...?fields,
        fieldName: await MultipartFile.fromFile(filePath, filename: fileName),
      });
      final res = await dio.post(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> downloadToFile(String urlOrPath, String savePath) async {
    try {
      final fullUrl = AppConfig.resolveUrl(urlOrPath);
      final token = await getToken();
      await dio.download(
        fullUrl,
        savePath,
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : {},
        ),
      );
    } catch (e) {
      throw parseError(e);
    }
  }
}
