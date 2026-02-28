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

  static const int _maxRetries = 3;

  AuthLocalDataSource? get _localDataSource =>
      GetIt.I.isRegistered<AuthLocalDataSource>()
          ? GetIt.I<AuthLocalDataSource>()
          : null;
  SessionManager? get _sessionManager =>
      GetIt.I.isRegistered<SessionManager>() ? GetIt.I<SessionManager>() : null;
  RefreshToken? get _refreshTokenUseCase =>
      GetIt.I.isRegistered<RefreshToken>() ? GetIt.I<RefreshToken>() : null;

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
      AppLogger.w(
          'AuthInterceptor: 401 Unauthorized detected on ${err.requestOptions.path}');

      // Get current retry count
      int retryCount = err.requestOptions.extra['retryCount'] ?? 0;

      if (retryCount >= _maxRetries) {
        AppLogger.e(
            'AuthInterceptor: Max retries ($_maxRetries) reached for 401, forcing logout');
        _sessionManager?.sessionExpired();
        return handler.next(err);
      }

      if (_isRefreshing) {
        // If already refreshing, wait for it or just fail this request and let subsequent ones retry
        // Better to just fail and let the next one retry with the new token
        AppLogger.d(
            'AuthInterceptor: Refresh already in progress, failing request ${err.requestOptions.path}');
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
          AppLogger.i(
              'AuthInterceptor: Attempting token refresh (attempt ${retryCount + 1})...');

          final result = await refreshTokenUseCase(tokenModel.refreshToken);

          _isRefreshing = false;

          await result.fold(
            (failure) async {
              AppLogger.e(
                  'AuthInterceptor: Token refresh use case failed: ${failure.message}');
              _sessionManager?.sessionExpired();
              return handler.next(err);
            },
            (newToken) async {
              AppLogger.i('AuthInterceptor: Token refreshed successfully');

              // Increment retry count
              err.requestOptions.extra['retryCount'] = retryCount + 1;

              // Update the Authorization header for the immediate retry
              err.requestOptions.headers['Authorization'] =
                  'Bearer ${newToken.accessToken}';

              // Execute the original request again via the provided main Dio
              final dioToUse = _mainDio;
              if (dioToUse != null) {
                try {
                  AppLogger.d(
                      'AuthInterceptor: Retrying request ${err.requestOptions.path}');
                  final retryResponse =
                      await dioToUse.fetch(err.requestOptions);
                  return handler.resolve(retryResponse);
                } on DioException catch (retryErr) {
                  // Recursively handles 401 on the retry if needed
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
          AppLogger.e(
              'AuthInterceptor: Unexpected error during refresh flow: $e');
          _sessionManager?.sessionExpired();
        }
      } else {
        AppLogger.w(
            'AuthInterceptor: No refresh token available, forcing logout');
        _sessionManager?.sessionExpired();
      }
    }
    return handler.next(err);
  }
}
