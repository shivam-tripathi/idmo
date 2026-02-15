import 'package:dio/dio.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../utils/logger.dart';
import 'api_constants.dart';
import 'session_manager.dart';

/// Interceptor to add JWT token to requests and handle token refresh
class AuthInterceptor extends Interceptor {
  final AuthLocalDataSource localDataSource;
  final SessionManager sessionManager;
  
  /// We use functions to get these to avoid circular dependencies during initialization
  final AuthRepository Function() getAuthRepository;
  final Dio Function() getDio;
  
  /// To avoid multiple simultaneous refresh requests
  bool _isRefreshing = false;

  AuthInterceptor({
    required this.localDataSource,
    required this.sessionManager,
    required this.getAuthRepository,
    required this.getDio,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokenModel = await localDataSource.getLastAuthToken();
    
    if (tokenModel != null) {
      options.headers['Authorization'] = 'Bearer ${tokenModel.accessToken}';
    }
    
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Don't attempt refresh if the error is already from the refresh endpoint
    if (err.requestOptions.path == ApiConstants.authRefresh) {
      AppLogger.e('AuthInterceptor: 401 on refresh endpoint, forcing logout');
      sessionManager.sessionExpired();
      return handler.next(err);
    }

    if (err.response?.statusCode == 401) {
      AppLogger.w('AuthInterceptor: 401 Unauthorized detected on ${err.requestOptions.path}');
      
      // Don't retry if we've already retried this request once
      if (err.requestOptions.extra['isRetry'] == true) {
        AppLogger.e('AuthInterceptor: 401 on retry, forcing logout');
        sessionManager.sessionExpired();
        return handler.next(err);
      }

      if (_isRefreshing) {
        return handler.next(err);
      }

      final tokenModel = await localDataSource.getLastAuthToken();
      if (tokenModel != null && tokenModel.refreshToken.isNotEmpty) {
        _isRefreshing = true;
        
        try {
          AppLogger.i('AuthInterceptor: Attempting token refresh...');
          final repository = getAuthRepository();
          final result = await repository.refreshToken(tokenModel.refreshToken);
          
          _isRefreshing = false;

          await result.fold(
            (failure) async {
              AppLogger.e('AuthInterceptor: Token refresh failed: ${failure.message}');
              sessionManager.sessionExpired();
              return handler.next(err);
            },
            (newToken) async {
              AppLogger.i('AuthInterceptor: Token refreshed successfully');
              
              // Mark this request as a retry to avoid infinite loops if it fails again
              err.requestOptions.extra['isRetry'] = true;
              
              // Retry the original request using the same Dio instance.
              // This ensures all other interceptors (logging, error mapping) are applied.
              // headers['Authorization'] will be updated by onRequest before the retry is sent.
              try {
                final response = await getDio().fetch(err.requestOptions);
                return handler.resolve(response);
              } on DioException catch (retryErr) {
                return handler.next(retryErr);
              }
            },
          );
          return;
        } catch (e) {
          _isRefreshing = false;
          AppLogger.e('AuthInterceptor: Unexpected error during refresh: $e');
          sessionManager.sessionExpired();
        }
      } else {
        AppLogger.w('AuthInterceptor: No refresh token available, forcing logout');
        sessionManager.sessionExpired();
      }
    }
    return handler.next(err);
  }
}
