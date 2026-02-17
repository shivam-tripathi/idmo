import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/parent_profile.dart';
import '../entities/privacy_settings.dart';
import '../entities/security_session.dart';
import '../entities/faq_item.dart';

/// Repository interface for settings operations
abstract class SettingsRepository {
  // Parent Profile

  /// Get the current parent's profile information
  Future<Either<Failure, ParentProfile>> getParentProfile();

  /// Update the parent's profile information
  Future<Either<Failure, ParentProfile>> updateParentProfile(
      ParentProfile profile);

  // Privacy Settings

  /// Get the current privacy settings
  Future<Either<Failure, PrivacySettings>> getPrivacySettings();

  /// Update privacy settings
  Future<Either<Failure, PrivacySettings>> updatePrivacySettings(
      PrivacySettings settings);

  /// Delete conversation history for a specific child
  Future<Either<Failure, Unit>> deleteConversationHistory(String childId);

  // Security

  /// Change the parent's password
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Get all active login sessions
  Future<Either<Failure, List<SecuritySession>>> getActiveSessions();

  /// Terminate a specific session
  Future<Either<Failure, Unit>> terminateSession(String sessionId);

  // Help & Support

  /// Get all FAQ items
  Future<Either<Failure, List<FaqItem>>> getFaqItems();

  /// Submit a support request
  Future<Either<Failure, Unit>> submitSupportRequest({
    required String subject,
    required String message,
    String? email,
  });
}
