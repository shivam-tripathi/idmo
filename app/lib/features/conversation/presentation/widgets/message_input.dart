import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/audio/progressive_tts_playback.dart';
import '../../../../core/audio/silence_detector.dart';
import '../../../../core/audio/streaming_stt_service.dart' as stt;
import '../../../../core/services/tts_service.dart';
import '../../../../core/storage/audio_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../injection_container.dart';
import '../../data/repositories/voice_config_repository.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';

/// Message input field with text and voice message capabilities
class MessageInput extends StatefulWidget {
  const MessageInput({Key? key}) : super(key: key);

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  static const int _maxRecordingDurationMs = 60000; // 60 seconds
  static const int _timerUpdateIntervalMs = 100;
  static const int _amplitudeIntervalMs = 200;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final SilenceDetector _silenceDetector = SilenceDetector();
  late AudioStorageService _audioStorage;
  StreamSubscription? _amplitudeSubscription;
  StreamSubscription? _transcriptSubscription;

  // Streaming STT support
  VoiceConfig? _voiceConfig;
  stt.StreamingSTTService? _streamingSTT;
  Timer? _fileStreamingTimer;
  Timer? _streamingFallbackTimer; // Timeout fallback if final transcript never arrives
  StreamSubscription? _connectionStateSubscription; // Fix #4: Track subscription
  String _liveTranscript = '';
  String _connectionStatus = '';
  bool _isLoadingConfig = false;

  bool _isRecording = false;
  bool _isStopping = false;
  int _recordingElapsedMs = 0;
  Timer? _recordingTimer;
  String _currentRecordingPath = '';
  bool _waitingForVoiceResponse = false;
  String? _pendingVoiceMessageId;
  Timer? _voiceResponseTimeout;

  @override
  void initState() {
    super.initState();
    _audioStorage = sl<AudioStorageService>();
    _loadVoiceConfig();
  }

  @override
  void dispose() {
    _amplitudeSubscription?.cancel();
    _transcriptSubscription?.cancel();
    _connectionStateSubscription?.cancel(); // Fix #4: Cancel connection state subscription
    _fileStreamingTimer?.cancel();
    _streamingFallbackTimer?.cancel();
    _voiceResponseTimeout?.cancel();
    _streamingSTT?.dispose();
    _controller.dispose();
    _focusNode.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  /// Load voice configuration from backend
  Future<void> _loadVoiceConfig() async {
    if (_isLoadingConfig) return;

    setState(() => _isLoadingConfig = true);

    try {
      final repo = sl<VoiceConfigRepository>();
      _voiceConfig = await repo.getVoiceConfig();
      AppLogger.i('MessageInput: Voice config loaded: $_voiceConfig');

      // Notify TTS service about streaming availability
      sl<TTSService>().updateStreamingAvailability(
        _voiceConfig?.shouldUseStreamingTts ?? false,
      );
    } catch (e) {
      AppLogger.e('MessageInput: Failed to load voice config', e);
      // Continue with batch mode as fallback
      _voiceConfig = null;
    } finally {
      if (mounted) {
        setState(() => _isLoadingConfig = false);
      }
    }
  }

  /// Format milliseconds to MM:SS display
  String _formatDuration(int ms) {
    final seconds = (ms / 1000).floor();
    final minutes = (seconds / 60).floor();
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Send text message
  void _sendMessage(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<ConversationBloc>().add(
          ConversationEvent.sendMessage(message: text),
        );

    _controller.clear();
    _focusNode.requestFocus();
  }

  /// Start recording timer
  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingElapsedMs = 0;

    _recordingTimer = Timer.periodic(
      const Duration(milliseconds: _timerUpdateIntervalMs),
      (timer) {
        setState(() {
          _recordingElapsedMs += _timerUpdateIntervalMs;
        });

        // Auto-stop at 60 seconds
        if (_recordingElapsedMs >= _maxRecordingDurationMs) {
          AppLogger.i('MessageInput: Recording limit reached, stopping...');
          _stopRecording(context);
        }
      },
    );
  }

  /// Stop recording timer
  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  /// Toggle recording on/off
  Future<void> _toggleRecording(
      BuildContext context, ConversationState state) async {
    if (_isRecording) {
      await _stopRecording(context);
      return;
    }

    await _startRecording(context, state);
  }

  /// Start voice recording (hybrid: streaming or batch)
  Future<void> _startRecording(
      BuildContext context, ConversationState state) async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission denied')),
          );
        }
        return;
      }

      // Check if streaming STT should be used
      final useStreaming = _voiceConfig?.shouldUseStreaming ?? false;

      if (useStreaming) {
        AppLogger.i('MessageInput: Starting streaming STT recording');
        await _startStreamingRecording(context, state);
      } else {
        AppLogger.i('MessageInput: Starting batch recording');
        await _startBatchRecording(context, state);
      }
    } catch (e) {
      AppLogger.e('MessageInput: Error starting recording', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
        );
      }
    }
  }

  /// Start batch recording (current implementation)
  Future<void> _startBatchRecording(
      BuildContext context, ConversationState state) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final filename = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      _currentRecordingPath = '${tempDir.path}/$filename';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          bitRate: 64000,
        ),
        path: _currentRecordingPath,
      );

      setState(() => _isRecording = true);
      _startRecordingTimer();

      // Voice activity detection via amplitude stream (batch mode)
      _silenceDetector.reset();
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = _recorder
          .onAmplitudeChanged(
              const Duration(milliseconds: _amplitudeIntervalMs))
          .listen((amp) {
        if (!mounted) return;
        _silenceDetector.update(amp.current,
            sampleIntervalMs: _amplitudeIntervalMs);
        if (_silenceDetector.shouldAutoStop) {
          AppLogger.i('MessageInput: Auto-stopping after silence');
          _stopRecording(context);
        }
      });

      AppLogger.i('MessageInput: Started batch recording to $_currentRecordingPath');
    } catch (e) {
      AppLogger.e('MessageInput: Error in batch recording', e);
      rethrow;
    }
  }

  /// Start streaming recording with live transcription
  Future<void> _startStreamingRecording(
      BuildContext context, ConversationState state) async {
    try {
      // Get streaming token from backend
      final repo = sl<VoiceConfigRepository>();
      final tokenResponse = await repo.getStreamingToken();

      // Initialize streaming service with enhanced features
      _streamingSTT = stt.StreamingSTTService(
        useNativeElevenLabsSdk: _voiceConfig?.clientElevenlabsSdk ?? false,
      );

      // Listen for connection state changes (Fix #4: Store subscription)
      _connectionStateSubscription?.cancel();
      _connectionStateSubscription = _streamingSTT!.connectionStateStream.listen((connectionState) {
        if (!mounted) return;

        setState(() {
          switch (connectionState) {
            case stt.ConnectionState.connecting:
              _connectionStatus = 'Connecting...';
              break;
            case stt.ConnectionState.connected:
              _connectionStatus = 'Connected';
              break;
            case stt.ConnectionState.reconnecting:
              _connectionStatus = 'Reconnecting...';
              break;
            case stt.ConnectionState.disconnected:
              _connectionStatus = 'Disconnected';
              break;
            case stt.ConnectionState.failed:
              _connectionStatus = 'Connection failed';
              break;
          }
        });
      });

      // Connect with token refresh support
      await _streamingSTT!.connect(
        tokenResponse.token,
        expiresIn: tokenResponse.expiresIn,
        onTokenRefreshNeeded: () async {
          AppLogger.i('MessageInput: Token refresh needed');
          try {
            final newToken = await repo.getStreamingToken();
            await _streamingSTT?.refreshToken(
              newToken.token,
              expiresIn: newToken.expiresIn,
            );
            AppLogger.i('MessageInput: Token refreshed successfully');
          } catch (e) {
            AppLogger.e('MessageInput: Token refresh failed', e);
          }
        },
      );

      // Listen for transcript events
      _transcriptSubscription?.cancel();
      _transcriptSubscription = _streamingSTT!.transcriptStream.listen(
        (event) {
          if (!mounted) return;

          setState(() {
            _liveTranscript = event.text;
          });

          AppLogger.d('MessageInput: Transcript event: $event');

          // When final transcript received, send to backend
          if (event.isFinal && event.text.isNotEmpty) {
            AppLogger.i('MessageInput: Final transcript: ${event.text}');
            _sendTranscriptToBackend(context, event.text);
          }
        },
        onError: (error) {
          AppLogger.e('MessageInput: Streaming STT error', error);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Streaming error: $error')),
            );
          }
          // Fallback to batch mode
          _cleanupStreaming();
          _startBatchRecording(context, state);
        },
      );

      // Start recording (PCM for streaming)
      final tempDir = await getTemporaryDirectory();
      final filename = 'voice_${DateTime.now().millisecondsSinceEpoch}.wav';
      _currentRecordingPath = '${tempDir.path}/$filename';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _currentRecordingPath,
      );

      setState(() => _isRecording = true);
      _startRecordingTimer();

      // Fix #3: Enable voice activity detection in streaming mode too
      _silenceDetector.reset();
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = _recorder
          .onAmplitudeChanged(
              const Duration(milliseconds: _amplitudeIntervalMs))
          .listen((amp) {
        if (!mounted) return;
        _silenceDetector.update(amp.current,
            sampleIntervalMs: _amplitudeIntervalMs);
        // Don't auto-stop in streaming mode, just detect speech
      });

      // Start real-time audio streaming
      // Wait a bit for file to be created
      await Future.delayed(const Duration(milliseconds: 500));

      _fileStreamingTimer = _streamingSTT!.startFileStreaming(
        filePath: _currentRecordingPath,
        chunkInterval: const Duration(milliseconds: 500),
        chunkSize: 8192, // 8KB chunks
      );

      AppLogger.i('MessageInput: Started streaming recording with real-time chunking');
    } catch (e) {
      AppLogger.e('MessageInput: Error starting streaming recording', e);
      // Fallback to batch mode
      _cleanupStreaming();
      await _startBatchRecording(context, state);
    }
  }

  /// Cleanup streaming resources
  void _cleanupStreaming() {
    _fileStreamingTimer?.cancel();
    _fileStreamingTimer = null;
    _streamingFallbackTimer?.cancel();
    _streamingFallbackTimer = null;
    _connectionStateSubscription?.cancel(); // Fix #4: Cancel subscription
    _connectionStateSubscription = null;
    _streamingSTT?.dispose();
    _streamingSTT = null;
  }

  /// Send transcript to backend via WebSocket (streaming mode)
  Future<void> _sendTranscriptToBackend(
      BuildContext context, String transcript) async {
    try {
      // Cancel fallback timer - we got the final transcript
      _streamingFallbackTimer?.cancel();
      _streamingFallbackTimer = null;

      final state = context.read<ConversationBloc>().state;
      final sessionId = state.sessionId;
      final childId = state.childId;

      if (sessionId == null || childId == null) {
        AppLogger.w('MessageInput: No session/child, cannot send transcript');
        return;
      }

      AppLogger.i('MessageInput: Sending transcript via WebSocket: $transcript');

      // Generate unique message ID for correlation
      final messageId = const Uuid().v4();
      _pendingVoiceMessageId = messageId;
      _waitingForVoiceResponse = true;

      // Start timeout to clear state if response never arrives (30 seconds)
      _voiceResponseTimeout?.cancel();
      _voiceResponseTimeout = Timer(const Duration(seconds: 30), () {
        if (_waitingForVoiceResponse && _pendingVoiceMessageId == messageId) {
          AppLogger.w('MessageInput: Voice response timeout after 30s, clearing state');
          if (mounted) {
            setState(() {
              _waitingForVoiceResponse = false;
              _pendingVoiceMessageId = null;
            });
          }
        }
      });

      // Send transcript via WebSocket with message ID (will stream response back)
      if (mounted) {
        context.read<ConversationBloc>().add(
              ConversationEvent.sendMessage(
                message: transcript,
                messageId: messageId,
              ),
            );
      }

      // Cleanup streaming service and temp file
      _deleteRecordingFile();
      _cleanupStreaming();
      setState(() {
        _liveTranscript = '';
        _connectionStatus = '';
      });
    } catch (e) {
      AppLogger.e('MessageInput: Error sending transcript', e);
      _voiceResponseTimeout?.cancel();
      _waitingForVoiceResponse = false;
      _pendingVoiceMessageId = null;
      // Cleanup temp file even on error
      _deleteRecordingFile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending message: $e')),
        );
      }
    }
  }

  /// Delete the current recording temp file, ignoring errors.
  void _deleteRecordingFile() {
    if (_currentRecordingPath.isNotEmpty) {
      try {
        File(_currentRecordingPath).delete();
      } catch (_) {}
    }
  }

  /// Synthesize text to speech and play audio
  Future<void> _synthesizeAndPlayTTS(String text, String sessionId) async {
    try {
      AppLogger.i('MessageInput: Synthesizing TTS for ${text.length} chars');

      final playbackResult = await ProgressiveTtsPlayback.play(
        ttsService: sl<TTSService>(),
        audioPlayer: _audioPlayer,
        text: text,
        muted: false,
      );
      if (playbackResult.audioBytes.isEmpty) return;

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final messageId = DateTime.now().millisecondsSinceEpoch.toString();
      final extension = playbackResult.audioFormat == 'mp3' ? 'mp3' : 'wav';
      final ttsPath = '${tempDir.path}/tts_$messageId.$extension';
      final ttsFile = File(ttsPath);
      await ttsFile.writeAsBytes(playbackResult.audioBytes, flush: true);

      // Save to persistent storage
      await _audioStorage.saveAudio(
        ttsFile,
        sessionId,
        'tts_$messageId',
      );

      AppLogger.i('MessageInput: TTS playback started');
    } catch (e) {
      AppLogger.e('MessageInput: TTS synthesis failed', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('TTS synthesis failed: $e')),
        );
      }
    }
  }

  /// Stop voice recording
  Future<void> _stopRecording(BuildContext context) async {
    if (!_isRecording || _isStopping) return;
    _isStopping = true;
    try {
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;

      final sessionId = context.read<ConversationBloc>().state.sessionId;
      if (sessionId == null) {
        AppLogger.w('MessageInput: No active session, discarding recording');
        _stopRecordingTimer();
        await _recorder.stop();
        _deleteRecordingFile();
        _cleanupStreaming();
        if (mounted) {
          setState(() {
            _isRecording = false;
            _liveTranscript = '';
            _connectionStatus = '';
          });
        }
        return;
      }

      _stopRecordingTimer();
      final path = await _recorder.stop();

      // If using streaming STT, commit the audio stream
      if (_streamingSTT != null && _streamingSTT!.isConnected) {
        AppLogger.i('MessageInput: Committing streaming STT');
        _streamingSTT!.commit();

        // Start fallback timer in case final transcript never arrives
        _streamingFallbackTimer?.cancel();
        _streamingFallbackTimer = Timer(const Duration(seconds: 10), () async {
          if (!mounted) return;

          AppLogger.w('MessageInput: Streaming timeout - falling back to batch mode');
          _cleanupStreaming();

          // Bug #2 fix: Graceful fallback to batch mode instead of just showing error
          if (_currentRecordingPath.isNotEmpty) {
            final recordingFile = File(_currentRecordingPath);
            if (!await recordingFile.exists()) {
              AppLogger.e('MessageInput: Fallback recording file missing');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Recording missing, please try again'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
              return;
            }

            // Bug #1 fix: Check for speech before fallback (avoid sending silent audio)
            if (!_silenceDetector.speechDetected) {
              AppLogger.i('MessageInput: Timeout fallback skipped - no speech detected');
              _deleteRecordingFile();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No voice detected in recording'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
              return;
            }

            AppLogger.i('MessageInput: Retrying with batch transcription');

            // Show fallback message to user
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Streaming failed, retrying with batch mode...'),
                duration: Duration(seconds: 2),
              ),
            );

            // Send via batch mode as fallback
            final state = context.read<ConversationBloc>().state;
            if (state.sessionId != null) {
              await _sendVoiceMessage(context, state.sessionId!, _currentRecordingPath);
            }
          }

          // Clean up state
          setState(() {
            _liveTranscript = '';
            _connectionStatus = '';
          });
        });

        // Don't dispose yet - wait for final transcript
      }

      setState(() => _isRecording = false);

      if (path != null && _currentRecordingPath.isNotEmpty) {
        // Fix #1: Only send batch voice message if NOT using streaming
        if (_streamingSTT != null) {
          AppLogger.i('MessageInput: Streaming mode, waiting for final transcript');
          // Transcript will be handled by _sendTranscriptToBackend when it arrives
          return;
        }

        // Discard recording if no meaningful speech was detected (batch mode only)
        if (!_silenceDetector.speechDetected) {
          AppLogger.i(
              'MessageInput: No speech detected, discarding recording');
          _deleteRecordingFile();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No voice detected, try again'),
                duration: Duration(seconds: 2),
              ),
            );
          }
          return;
        }

        AppLogger.i('MessageInput: Stopped recording, sending voice message (batch mode)');
        await _sendVoiceMessage(context, sessionId, _currentRecordingPath);
      } else {
        AppLogger.w('MessageInput: Recording stopped but no file path');
      }
    } catch (e) {
      AppLogger.e('MessageInput: Error stopping recording', e);
      setState(() => _isRecording = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping recording: $e')),
        );
      }
    } finally {
      _isStopping = false;
    }
  }

  /// Send voice message (batch mode with STT + WebSocket streaming)
  Future<void> _sendVoiceMessage(
    BuildContext context,
    String sessionId,
    String recordingPath,
  ) async {
    try {
      final state = context.read<ConversationBloc>().state;
      final childId = state.childId;

      if (childId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No child session')),
        );
        return;
      }

      // Save audio file to storage
      final audioStorageMessageId = DateTime.now().millisecondsSinceEpoch.toString();
      final recordingFile = File(recordingPath);
      final storagePath = await _audioStorage.saveAudio(
        recordingFile,
        sessionId,
        audioStorageMessageId,
      );

      AppLogger.i('MessageInput: Saved audio to storage: $storagePath');

      final repository = sl<ConversationRepository>();
      final useAudioPassthrough = _voiceConfig?.shouldUseAudioPassthrough ?? false;

      if (useAudioPassthrough) {
        AppLogger.i('MessageInput: Sending voice via backend audio passthrough');
        _voiceResponseTimeout?.cancel();
        _waitingForVoiceResponse = false;
        _pendingVoiceMessageId = null;
        final voiceResult = await repository.sendVoiceTurn(
          sessionId: sessionId,
          childId: childId,
          filePath: recordingPath,
        );

        final voiceResponse = voiceResult.fold(
          (failure) => throw Exception(failure.message),
          (response) => response,
        );

        if (mounted) {
          context.read<ConversationBloc>().add(
                ConversationEvent.voiceResponseReceived(
                  transcript: voiceResponse.transcript,
                  responseText: voiceResponse.responseText,
                  mode: voiceResponse.mode,
                  energyLevel: voiceResponse.energyLevel,
                  shouldAssess: voiceResponse.shouldAssess,
                  activeSkills: voiceResponse.activeSkills,
                  skillAttempted: voiceResponse.skillAttempted,
                  safetyFlags: voiceResponse.safetyFlags,
                  alignment: voiceResponse.alignment,
                ),
              );
        }

        if (voiceResponse.responseText.isNotEmpty) {
          _synthesizeAndPlayTTS(voiceResponse.responseText, sessionId);
        }
      } else {
        // Transcript-first path: transcribe then stream text response
        AppLogger.i('MessageInput: Transcribing audio via batch STT');
        final transcriptResult = await repository.transcribeAudio(
          childId: childId,
          filePath: recordingPath,
        );

        final transcript = transcriptResult.fold(
          (failure) {
            throw Exception(failure.message);
          },
          (text) => text,
        );

        AppLogger.i('MessageInput: Transcription successful: $transcript');

        // Step 2: Send transcript via WebSocket with message ID for correlation
        final wsMessageId = const Uuid().v4();
        _pendingVoiceMessageId = wsMessageId;
        _waitingForVoiceResponse = true;

        // Start timeout to clear state if response never arrives (30 seconds)
        _voiceResponseTimeout?.cancel();
        _voiceResponseTimeout = Timer(const Duration(seconds: 30), () {
          if (_waitingForVoiceResponse && _pendingVoiceMessageId == wsMessageId) {
            AppLogger.w('MessageInput: Voice response timeout after 30s, clearing state');
            if (mounted) {
              setState(() {
                _waitingForVoiceResponse = false;
                _pendingVoiceMessageId = null;
              });
            }
          }
        });

        if (mounted) {
          context.read<ConversationBloc>().add(
                ConversationEvent.sendMessage(
                  message: transcript,
                  messageId: wsMessageId,
                ),
              );
        }
      }

      // Delete temp recording file after successful transcription
      _deleteRecordingFile();
    } catch (e) {
      AppLogger.e('MessageInput: Error sending voice message', e);
      _voiceResponseTimeout?.cancel();
      _waitingForVoiceResponse = false;
      _pendingVoiceMessageId = null;
      // Delete temp file even on error
      _deleteRecordingFile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending voice message: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConversationBloc, ConversationState>(
      listener: (context, state) {
        state.maybeWhen(
          messageSuccess: (sessionId, childId, messages, lastResponse, sourceMessageId) {
            // Check if we're waiting for a voice response
            if (_waitingForVoiceResponse && _pendingVoiceMessageId != null) {
              // Cancel timeout on any messageSuccess while waiting
              // This prevents misleading "timeout" logs if a different message completed
              _voiceResponseTimeout?.cancel();

              // Match by message ID for reliable correlation
              if (sourceMessageId != null && sourceMessageId == _pendingVoiceMessageId) {
                // ID MATCHED - This is our voice response
                AppLogger.i('MessageInput: Voice message ID matched ($sourceMessageId), triggering TTS');

                // Clear state now that we've handled this voice message
                _waitingForVoiceResponse = false;
                _pendingVoiceMessageId = null;

                // Play TTS
                if (lastResponse != null) {
                  final responseText = lastResponse.responseText;
                  if (responseText.isNotEmpty) {
                    _synthesizeAndPlayTTS(responseText, sessionId);
                  } else {
                    AppLogger.w('MessageInput: Response text empty, skipping TTS');
                  }
                }
              } else {
                // No match - this is a different message (e.g., text message while waiting for voice)
                // Keep waiting for the voice response, but timeout is already canceled above
                AppLogger.d(
                  'MessageInput: Message ID mismatch - waiting for "$_pendingVoiceMessageId", '
                  'got "$sourceMessageId" - keeping voice response pending'
                );
              }
            }
          },
          error: (message, sessionId, childId, messages) {
            // Reset voice response tracking on error
            if (_waitingForVoiceResponse) {
              AppLogger.w('MessageInput: Error state, clearing voice response flag');

              // Cancel timeout
              _voiceResponseTimeout?.cancel();

              // Clear state
              _waitingForVoiceResponse = false;
              _pendingVoiceMessageId = null;
            }
          },
          orElse: () {},
        );
      },
      child: BlocBuilder<ConversationBloc, ConversationState>(
        builder: (context, state) {
          final isLoading = state.isLoading || state.isStreaming;
          final canInteract =
              !isLoading && state.sessionId != null && !_isRecording;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Recording indicator (shown during recording)
                if (_isRecording)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(Icons.mic, color: Colors.red.shade600, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _streamingSTT != null ? 'Recording (live)...' : 'Recording...',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (_connectionStatus.isNotEmpty)
                                    Text(
                                      _connectionStatus,
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _formatDuration(_recordingElapsedMs),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ),
                    // Live transcript display (streaming mode only)
                    if (_liveTranscript.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          _liveTranscript,
                          style: TextStyle(
                            color: Colors.blue.shade900,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_isRecording) const SizedBox(height: 8),
                // Input row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        enabled: canInteract,
                        decoration: InputDecoration(
                          hintText: _isRecording
                              ? 'Recording in progress...'
                              : isLoading
                                  ? 'Waiting for response...'
                                  : 'Type a message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) =>
                            canInteract ? _sendMessage(context) : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed:
                          canInteract ? () => _sendMessage(context) : null,
                      icon: const Icon(Icons.send),
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: (!isLoading && state.sessionId != null)
                          ? () => _toggleRecording(context, state)
                          : null,
                      icon: Icon(_isRecording ? Icons.stop_circle : Icons.mic),
                      color: _isRecording
                          ? Colors.red.shade600
                          : Theme.of(context).primaryColor,
                      iconSize: _isRecording ? 28 : 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
    );
  }
}
