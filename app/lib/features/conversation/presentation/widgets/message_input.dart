import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../../../core/audio/silence_detector.dart';
import '../../../../core/storage/audio_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../injection_container.dart';
import '../../domain/usecases/send_voice_turn.dart';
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

  bool _isRecording = false;
  bool _isStopping = false;
  int _recordingElapsedMs = 0;
  Timer? _recordingTimer;
  String _currentRecordingPath = '';

  @override
  void initState() {
    super.initState();
    _audioStorage = sl<AudioStorageService>();
  }

  @override
  void dispose() {
    _amplitudeSubscription?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    super.dispose();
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

  /// Start voice recording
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

      // Voice activity detection via amplitude stream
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

      AppLogger.i('MessageInput: Started recording to $_currentRecordingPath');
    } catch (e) {
      AppLogger.e('MessageInput: Error starting recording', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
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
        if (mounted) {
          setState(() => _isRecording = false);
        }
        return;
      }

      _stopRecordingTimer();
      final path = await _recorder.stop();

      setState(() => _isRecording = false);

      if (path != null && _currentRecordingPath.isNotEmpty) {
        // Discard recording if no meaningful speech was detected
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

        AppLogger.i('MessageInput: Stopped recording, sending voice message');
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

  /// Send voice message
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
      final messageId = DateTime.now().millisecondsSinceEpoch.toString();
      final recordingFile = File(recordingPath);
      final storagePath = await _audioStorage.saveAudio(
        recordingFile,
        sessionId,
        messageId,
      );

      AppLogger.i('MessageInput: Saved audio to storage: $storagePath');

      // Send voice message
      final useCase = sl<SendVoiceTurnUseCase>();
      final result = await useCase(SendVoiceTurnParams(
        sessionId: sessionId,
        childId: childId,
        filePath: recordingPath,
      ));

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${failure.message}')),
          );
        },
        (response) async {
          // Update UI with transcript + response text
          if (mounted) {
            context.read<ConversationBloc>().add(
                  ConversationEvent.voiceResponseReceived(
                    transcript: response.transcript,
                    responseText: response.responseText,
                  ),
                );
          }

          // Save TTS response audio
          if (response.audioBase64 != null &&
              response.audioBase64!.isNotEmpty) {
            try {
              final bytes = base64Decode(response.audioBase64!);
              final tempDir = await getTemporaryDirectory();
              final ttsPath = '${tempDir.path}/tts_$messageId.wav';
              final ttsFile = File(ttsPath);
              await ttsFile.writeAsBytes(bytes, flush: true);

              // Save to storage for persistence
              await _audioStorage.saveAudio(
                ttsFile,
                sessionId,
                'tts_$messageId',
              );

              // Play audio if mounted
              if (mounted) {
                await _audioPlayer.setFilePath(ttsPath);
                await _audioPlayer.play();
              }
            } catch (e) {
              AppLogger.e('MessageInput: Error handling TTS audio', e);
            }
          }
        },
      );
    } catch (e) {
      AppLogger.e('MessageInput: Error sending voice message', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending voice message: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationBloc, ConversationState>(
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
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(Icons.mic, color: Colors.red.shade600, size: 20),
                        const SizedBox(width: 12),
                        const Text(
                          'Recording...',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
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
    );
  }
}
