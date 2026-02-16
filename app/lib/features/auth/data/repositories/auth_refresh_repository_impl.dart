import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/repositories/auth_refresh_repository.dart';
import '../models/auth_token_model.dart';
import '../datasources/auth_local_data_source.dart';

import 'package:app/core/utils/logger.dart';

class AuthRefreshRepositoryImpl implements AuthRefreshRepository {
  late final Dio _dio;
  final AuthLocalDataSource localDataSource;

  AuthRefreshRepositoryImpl({required this.localDataSource}) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: ApiConstants.defaultHeaders,
    ));
    
    // Use the standard AppLogger for consistent diagnostics
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        AppLogger.d('[Refresh-API Request] ${options.method} ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        AppLogger.d('[Refresh-API Response] ${response.statusCode}');
        return handler.next(response);
      },
      onError: (error, handler) {
        AppLogger.e('[Refresh-API Error] ${error.message}');
        return handler.next(error);
      },
    ));
  }

  @override
  Future<Either<Failure, AuthToken>> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiConstants.authRefresh,
        data: {'refresh_token': refreshToken},
      );
      
      if (response.data is Map<String, dynamic>) {
        final model = AuthTokenModel.fromJson(response.data);
        return Right(model.toDomain());
      } else {
        return const Left(ServerFailure('Invalid refresh response format'));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> saveToken(AuthToken token) async {
    await localDataSource.cacheAuthToken(AuthTokenModel.fromDomain(token));
  }
}
