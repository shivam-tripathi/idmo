import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/parent_profile_model.dart';
import '../models/privacy_settings_model.dart';
import '../models/security_session_model.dart';
import '../models/faq_item_model.dart';
import '../models/support_request_model.dart';

/// Remote data source for settings-related API calls
abstract class SettingsRemoteDataSource {
  /// Get parent profile from /auth/me
  Future<ParentProfileModel> getParentProfile();

  /// Update parent profile via PUT /auth/me
  Future<ParentProfileModel> updateParentProfile(ParentProfileModel profile);

  /// Get privacy settings from /api/v1/settings/privacy
  Future<PrivacySettingsModel> getPrivacySettings();

  /// Update privacy settings via PUT /api/v1/settings/privacy
  Future<PrivacySettingsModel> updatePrivacySettings(
      PrivacySettingsModel settings);

  /// Delete conversation history via DELETE /api/v1/conversations/history
  Future<void> deleteConversationHistory(String childId);

  /// Change password via POST /auth/change-password
  Future<void> changePassword(String currentPassword, String newPassword);

  /// Get active sessions from GET /auth/sessions
  Future<List<SecuritySessionModel>> getActiveSessions();

  /// Terminate session via DELETE /auth/sessions/{sessionId}
  Future<void> terminateSession(String sessionId);

  /// Get FAQ items from GET /api/v1/support/faq
  Future<List<FaqItemModel>> getFaqItems();

  /// Submit support request via POST /api/v1/support/request
  Future<void> submitSupportRequest(SupportRequestModel request);
}

/// Implementation of SettingsRemoteDataSource using ApiClient
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final ApiClient apiClient;

  SettingsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ParentProfileModel> getParentProfile() async {
    try {
      final response = await apiClient.get('/auth/me');
      return ParentProfileModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to get parent profile: $e');
    }
  }

  @override
  Future<ParentProfileModel> updateParentProfile(
      ParentProfileModel profile) async {
    try {
      final response = await apiClient.put(
        '/auth/me',
        data: profile.toJson(),
      );
      return ParentProfileModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to update parent profile: $e');
    }
  }

  @override
  Future<PrivacySettingsModel> getPrivacySettings() async {
    try {
      final response = await apiClient.get('/api/v1/settings/privacy');
      return PrivacySettingsModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to get privacy settings: $e');
    }
  }

  @override
  Future<PrivacySettingsModel> updatePrivacySettings(
      PrivacySettingsModel settings) async {
    try {
      final response = await apiClient.put(
        '/api/v1/settings/privacy',
        data: settings.toJson(),
      );
      return PrivacySettingsModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to update privacy settings: $e');
    }
  }

  @override
  Future<void> deleteConversationHistory(String childId) async {
    try {
      await apiClient.delete('/api/v1/conversations/history/$childId');
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to delete conversation history: $e');
    }
  }

  @override
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      await apiClient.post(
        '/auth/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to change password: $e');
    }
  }

  @override
  Future<List<SecuritySessionModel>> getActiveSessions() async {
    try {
      final response = await apiClient.get('/auth/sessions');
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) =>
              SecuritySessionModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to get active sessions: $e');
    }
  }

  @override
  Future<void> terminateSession(String sessionId) async {
    try {
      await apiClient.delete('/auth/sessions/$sessionId');
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to terminate session: $e');
    }
  }

  @override
  Future<List<FaqItemModel>> getFaqItems() async {
    try {
      final response = await apiClient.get('/api/v1/support/faq');
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => FaqItemModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to get FAQ items: $e');
    }
  }

  @override
  Future<void> submitSupportRequest(SupportRequestModel request) async {
    try {
      await apiClient.post(
        '/api/v1/support/request',
        data: request.toJson(),
      );
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } catch (e) {
      throw ServerException('Failed to submit support request: $e');
    }
  }

  /// Handle DioException and return appropriate error message
  String _handleDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // Try to extract error message from response
      String message = 'Server error occurred';
      if (data is Map<String, dynamic>) {
        message = data['message'] ?? data['error'] ?? message;
      }

      switch (statusCode) {
        case 400:
          return 'Bad request: $message';
        case 401:
          return 'Unauthorized: $message';
        case 403:
          return 'Forbidden: $message';
        case 404:
          return 'Not found: $message';
        case 500:
          return 'Internal server error: $message';
        default:
          return 'Server error ($statusCode): $message';
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'Connection error. Please check your internet connection.';
    } else {
      return 'Network error: ${error.message}';
    }
  }
}
