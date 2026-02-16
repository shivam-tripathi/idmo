import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:app/features/auth/domain/usecases/refresh_token.dart';
import 'package:app/core/utils/logger.dart';
import 'api_constants.dart';
import 'session_manager.dart';

/// Interceptor to add JWT token to requests and handle token refresh.
/// 
/// Uses a specialized RefreshToken use case to handle the logic of 
/// refreshing and caching tokens without re-entering the main ApiClient.
class AuthInterceptor extends Interceptor {
  AuthInterceptor();

  AuthLocalDataSource? get _localDataSource =>
      GetIt.I.isRegistered<AuthLocalDataSource>()
          ? GetIt.I<AuthLocalDataSource>()
          : null;
  SessionManager? get _sessionManager =>
      GetIt.I.isRegistered<SessionManager>()
          ? GetIt.I<SessionManager>()
          : null;
  RefreshToken? get _refreshTokenUseCase =>
      GetIt.I.isRegistered<RefreshToken>()
          ? GetIt.I<RefreshToken>()
          : null;

  /// Reference to the main Dio instance for retries.
  /// Set by ApiClient after construction to avoid DI cycles.
  Dio? _mainDio;
  void setMainDio(Dio dio) => _mainDio = dio;

  /// To avoid multiple simultaneous refresh requests
  bool _isRefreshing = false;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip adding token for refresh endpoint
    if (options.path == ApiConstants.authRefresh) {
      return handler.next(options);
    }

    final localDataSource = _localDataSource;
    if (localDataSource == null) {
      AppLogger.w(
        'AuthInterceptor: AuthLocalDataSource is not registered, skipping auth header',
      );
      return handler.next(options);
    }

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
      _sessionManager?.sessionExpired();
      return handler.next(err);
    }

    if (err.response?.statusCode == 401) {
      AppLogger.w('AuthInterceptor: 401 Unauthorized detected on ${err.requestOptions.path}');
      
      // Don't retry if we've already retried this request once
      if (err.requestOptions.extra['isRetry'] == true) {
        AppLogger.e('AuthInterceptor: 401 on retry, forcing logout');
        _sessionManager?.sessionExpired();
        return handler.next(err);
      }

      if (_isRefreshing) {
        // If already refreshing, fail this request
        return handler.next(err);
      }

      final localDataSource = _localDataSource;
      final refreshTokenUseCase = _refreshTokenUseCase;
      if (localDataSource == null || refreshTokenUseCase == null) {
        AppLogger.e(
          'AuthInterceptor: Missing refresh dependencies (AuthLocalDataSource/RefreshToken)',
        );
        _sessionManager?.sessionExpired();
        return handler.next(err);
      }

      final tokenModel = await localDataSource.getLastAuthToken();
      if (tokenModel != null && tokenModel.refreshToken.isNotEmpty) {
        _isRefreshing = true;
        
        try {
          AppLogger.i('AuthInterceptor: Attempting token refresh via use case...');
          
          final result = await refreshTokenUseCase(tokenModel.refreshToken);
          
          _isRefreshing = false;

          await result.fold(
            (failure) async {
              AppLogger.e('AuthInterceptor: Token refresh use case failed: ${failure.message}');
              _sessionManager?.sessionExpired();
              return handler.next(err);
            },
            (newToken) async {
              AppLogger.i('AuthInterceptor: Token refreshed successfully');
              
              // Mark this request as a retry to avoid infinite loops
              err.requestOptions.extra['isRetry'] = true;
              
              // Update the Authorization header for the immediate retry
              err.requestOptions.headers['Authorization'] = 'Bearer ${newToken.accessToken}';
              
              // Execute the original request again via the provided main Dio
              final dioToUse = _mainDio;
              if (dioToUse != null) {
                try {
                  final retryResponse = await dioToUse.fetch(err.requestOptions);
                  return handler.resolve(retryResponse);
                } on DioException catch (retryErr) {
                  return handler.next(retryErr);
                }
              } else {
                AppLogger.e(
                  'AuthInterceptor: Main Dio not set, cannot retry',
                );
                _sessionManager?.sessionExpired();
                return handler.next(err);
              }
            },
          );
          return;
        } catch (e) {
          _isRefreshing = false;
          AppLogger.e('AuthInterceptor: Unexpected error during refresh flow: $e');
          _sessionManager?.sessionExpired();
        }
      } else {
        AppLogger.w('AuthInterceptor: No refresh token available, forcing logout');
        _sessionManager?.sessionExpired();
      }
    }
    return handler.next(err);
  }
}
