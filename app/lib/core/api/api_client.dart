import 'package:dio/dio.dart';
import '../utils/logger.dart';
import 'api_constants.dart';
import 'auth_interceptor.dart';

/// Dio client for making HTTP requests
class ApiClient {
  late final Dio _dio;

  ApiClient({AuthInterceptor? authInterceptor}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: ApiConstants.defaultHeaders,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_loggingInterceptor());
    _dio.interceptors.add(_errorInterceptor());
    
    // Add Auth Interceptor if provided
    if (authInterceptor != null) {
      _dio.interceptors.add(authInterceptor);
      authInterceptor.setMainDio(_dio);
    }
  }

  Dio get dio => _dio;

  /// Logging interceptor for debugging
  Interceptor _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        AppLogger.d('[API Request] ${options.method} ${options.path}');
        if (options.data != null) {
          AppLogger.v('[API Request Data] ${_redactSensitiveData(options.data)}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        AppLogger.i('[API Response] ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (error, handler) {
        AppLogger.e('[API Error] ${error.requestOptions.path}', error, error.stackTrace);
        handler.next(error);
      },
    );
  }

  dynamic _redactSensitiveData(dynamic data) {
    const sensitiveKeys = {
      'password',
      'token',
      'access_token',
      'refresh_token',
      'id_token',
      'authorization',
      'jwt',
    };

    if (data is FormData) {
      return {
        'fields': data.fields.map((e) => e.key).toList(),
        'files': data.files.map((e) => e.key).toList(),
      };
    }

    if (data is Map) {
      return data.map((key, value) {
        final keyStr = key.toString().toLowerCase();
        if (sensitiveKeys.contains(keyStr)) {
          return MapEntry(key, '***REDACTED***');
        }
        return MapEntry(key, _redactSensitiveData(value));
      });
    }

    if (data is List) {
      return data.map(_redactSensitiveData).toList();
    }

    return data;
  }

  /// Error interceptor for handling common errors
  Interceptor _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        // Handle specific error codes
        if (error.response?.statusCode == 401) {
          AppLogger.w('[API] Unauthorized - 401');
        } else if (error.response?.statusCode == 404) {
          AppLogger.w('[API] Not found - 404');
        } else if (error.response?.statusCode == 500) {
          AppLogger.e('[API] Server error - 500');
        }
        handler.next(error);
      },
    );
  }

  /// GET request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PATCH request
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Multipart POST (file upload)
  Future<Response> postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    required String fileField,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      ...fields,
      fileField: await MultipartFile.fromFile(filePath),
    });

    return await _dio.post(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }
}
