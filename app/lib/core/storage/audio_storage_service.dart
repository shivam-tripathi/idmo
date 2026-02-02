import 'dart:io';

/// Audio storage service interface
/// Allows implementations for different backends (local, S3, etc.)
abstract class AudioStorageService {
  /// Save audio file and return the storage path/URL
  /// Can be local path, S3 URL, or other storage location
  Future<String> saveAudio(File audioFile, String sessionId, String messageId);

  /// Retrieve audio file by path/URL
  /// Returns null if not found
  Future<File?> getAudio(String storagePath);

  /// Delete audio file
  Future<void> deleteAudio(String storagePath);

  /// Get all audio files for a session
  Future<List<String>> listSessionAudio(String sessionId);

  /// Clear all audio for a session
  Future<void> clearSessionAudio(String sessionId);
}
