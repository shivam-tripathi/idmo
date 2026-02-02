import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:app/core/utils/logger.dart';
import 'audio_storage_service.dart';

/// Local file system audio storage implementation
/// Stores audio files in app's documents directory
/// Can be migrated to S3 or other cloud storage by creating a new implementation
class LocalAudioStorageService implements AudioStorageService {
  static const String _audioDirectoryName = 'audio_cache';

  /// Get the audio storage directory
  Future<Directory> _getAudioDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${appDir.path}/$_audioDirectoryName');

    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
      AppLogger.i('LocalAudioStorageService: Created audio directory at ${audioDir.path}');
    }

    return audioDir;
  }

  @override
  Future<String> saveAudio(File audioFile, String sessionId, String messageId) async {
    try {
      final audioDir = await _getAudioDirectory();

      // Create session subdirectory
      final sessionDir = Directory('${audioDir.path}/$sessionId');
      if (!await sessionDir.exists()) {
        await sessionDir.create(recursive: true);
      }

      // Save with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = '${messageId}_$timestamp.wav';
      final savedFile = File('${sessionDir.path}/$filename');

      // Copy audio file to storage
      await audioFile.copy(savedFile.path);

      AppLogger.i(
        'LocalAudioStorageService: Saved audio for message $messageId at ${savedFile.path}',
      );

      return savedFile.path;
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error saving audio for message $messageId',
        e,
        stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<File?> getAudio(String storagePath) async {
    try {
      final file = File(storagePath);

      if (!await file.exists()) {
        AppLogger.w('LocalAudioStorageService: Audio file not found at $storagePath');
        return null;
      }

      return file;
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error retrieving audio from $storagePath',
        e,
        stackTrace,
      );
      return null;
    }
  }

  @override
  Future<void> deleteAudio(String storagePath) async {
    try {
      final file = File(storagePath);

      if (await file.exists()) {
        await file.delete();
        AppLogger.i('LocalAudioStorageService: Deleted audio at $storagePath');
      }
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error deleting audio at $storagePath',
        e,
        stackTrace,
      );
    }
  }

  @override
  Future<List<String>> listSessionAudio(String sessionId) async {
    try {
      final audioDir = await _getAudioDirectory();
      final sessionDir = Directory('${audioDir.path}/$sessionId');

      if (!await sessionDir.exists()) {
        return [];
      }

      final files = await sessionDir.list().toList();
      final audioPaths = files
          .whereType<File>()
          .map((f) => f.path)
          .toList();

      AppLogger.i(
        'LocalAudioStorageService: Found ${audioPaths.length} audio files for session $sessionId',
      );

      return audioPaths;
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error listing audio for session $sessionId',
        e,
        stackTrace,
      );
      return [];
    }
  }

  @override
  Future<void> clearSessionAudio(String sessionId) async {
    try {
      final audioDir = await _getAudioDirectory();
      final sessionDir = Directory('${audioDir.path}/$sessionId');

      if (await sessionDir.exists()) {
        await sessionDir.delete(recursive: true);
        AppLogger.i('LocalAudioStorageService: Cleared all audio for session $sessionId');
      }
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error clearing audio for session $sessionId',
        e,
        stackTrace,
      );
    }
  }

  /// Clear all audio files (cleanup)
  Future<void> clearAllAudio() async {
    try {
      final audioDir = await _getAudioDirectory();
      if (await audioDir.exists()) {
        await audioDir.delete(recursive: true);
        AppLogger.i('LocalAudioStorageService: Cleared all audio files');
      }
    } catch (e, stackTrace) {
      AppLogger.e(
        'LocalAudioStorageService: Error clearing all audio',
        e,
        stackTrace,
      );
    }
  }
}
