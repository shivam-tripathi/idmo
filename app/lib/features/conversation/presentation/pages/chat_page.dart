import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../../../core/storage/audio_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/message.dart';
import '../../domain/usecases/send_voice_turn.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';
import '../../../characters/domain/entities/character.dart';

/// Immersive, voice-first chat screen for student experience
class ChatPage extends StatefulWidget {
  final String childId;
  final Character character;

  const ChatPage({
    Key? key,
    required this.childId,
    required this.character,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const int _maxRecordingDurationMs = 60000; // 60 seconds
  static const int _timerUpdateIntervalMs = 100;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  late AudioStorageService _audioStorage;

  bool _isRecording = false;
  bool _showTextInput = false;
  bool _isMuted = false;
  int _recordingElapsedMs = 0;
  Timer? _recordingTimer;
  String _currentRecordingPath = '';
  final TextEditingController _textController = TextEditingController();
  late final ConversationBloc _conversationBloc;

  @override
  void initState() {
    super.initState();
    _audioStorage = sl<AudioStorageService>();
    _conversationBloc = sl<ConversationBloc>()
      ..add(ConversationEvent.createSession(
        childId: widget.childId,
        characterId: widget.character.id,
      ));
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _textController.dispose();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    _recorder.stop();
    _recorder.dispose();
    _conversationBloc.close();
    super.dispose();
  }

  /// Format milliseconds to MM:SS display
  String _formatDuration(int ms) {
    final seconds = (ms / 1000).floor();
    final minutes = (seconds / 60).floor();
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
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
          AppLogger.i('ChatPage: Recording limit reached, stopping...');
          _stopRecording();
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
  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
      return;
    }

    await _startRecording();
  }

  /// Start voice recording
  Future<void> _startRecording() async {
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

      AppLogger.i('ChatPage: Started recording to $_currentRecordingPath');
    } catch (e) {
      AppLogger.e('ChatPage: Error starting recording', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
        );
      }
    }
  }

  /// Stop voice recording
  Future<void> _stopRecording() async {
    try {
      final sessionId = context.read<ConversationBloc>().state.sessionId;
      if (sessionId == null) {
        AppLogger.w('ChatPage: No active session, discarding recording');
        _stopRecordingTimer();
        await _recorder.stop();
        if (mounted) {
          setState(() => _isRecording = false);
        }
        return;
      }

      _stopRecordingTimer();
      final path = await _recorder.stop();

      setState(() => _isRecording = false);

      if (path != null && _currentRecordingPath.isNotEmpty) {
        AppLogger.i('ChatPage: Stopped recording, sending voice message');
        await _sendVoiceMessage(sessionId, _currentRecordingPath);
      } else {
        AppLogger.w('ChatPage: Recording stopped but no file path');
      }
    } catch (e) {
      AppLogger.e('ChatPage: Error stopping recording', e);
      setState(() => _isRecording = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping recording: $e')),
        );
      }
    }
  }

  /// Send voice message
  Future<void> _sendVoiceMessage(String sessionId, String recordingPath) async {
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

      AppLogger.i('ChatPage: Saved audio to storage: $storagePath');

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

              // Play audio if mounted and not muted
              if (mounted && !_isMuted) {
                await _audioPlayer.setFilePath(ttsPath);
                await _audioPlayer.play();
              }
            } catch (e) {
              AppLogger.e('ChatPage: Error handling TTS audio', e);
            }
          }
        },
      );
    } catch (e) {
      AppLogger.e('ChatPage: Error sending voice message', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending voice message: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _conversationBloc,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _getGradientColor(widget.character.id).shade900,
                _getGradientColor(widget.character.id).shade800,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, widget.character),
                Expanded(
                  child: BlocConsumer<ConversationBloc, ConversationState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        error: (message, _, __, ___) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        },
                        orElse: () {},
                      );
                    },
                    builder: (context, state) {
                      final messages = state.maybeWhen(
                        sessionReady: (_, __) => <Message>[],
                        sendingMessage: (_, __, m, ___) => m,
                        streaming: (_, __, m, ___, ____) => m,
                        messageSuccess: (_, __, m, ___) => m,
                        historyLoaded: (_, __, m) => m,
                        error: (_, __, ___, m) => m ?? [],
                        orElse: () => <Message>[],
                      );

                      final streamingText = state.maybeWhen(
                        streaming: (_, __, ___, text, ____) => text,
                        orElse: () => null,
                      );

                      final isLoading = state.maybeWhen(
                        sendingMessage: (_, __, ___, ____) => true,
                        orElse: () => false,
                      );

                      return _buildImmersiveContent(
                        context,
                        character: widget.character,
                        messages: messages,
                        streamingText: streamingText,
                        isLoading: isLoading,
                      );
                    },
                  ),
                ),
                if (_showTextInput) _buildTextInputBar(context),
                if (!_showTextInput) _buildVoiceControls(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  MaterialColor _getGradientColor(String charId) {
    if (charId.contains('sparky')) return Colors.indigo;
    if (charId.contains('luna')) return Colors.purple;
    if (charId.contains('dexter')) return Colors.orange;
    return Colors.indigo;
  }

  Widget _buildHeader(BuildContext context, Character character) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Column(
            children: [
              Text(
                character.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildImmersiveContent(
    BuildContext context, {
    required Character character,
    required List<Message> messages,
    required String? streamingText,
    required bool isLoading,
  }) {
    final lastAssistantMessage = streamingText ??
        (messages.isNotEmpty
            ? messages.last.role == MessageRole.assistant
                ? messages.last.content
                : ''
            : character.greetingMessage);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        // Character Avatar with Glow
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border:
                    Border.all(color: Colors.white.withOpacity(0.5), width: 8),
              ),
              child: ClipOval(
                child: Image.network(
                  character.avatarUrl ?? '',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        // Speech Bubble
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              lastAssistantMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.indigo,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  void _sendTextMessage(BuildContext context) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    context.read<ConversationBloc>().add(
          ConversationEvent.sendMessage(message: text),
        );

    _textController.clear();
  }

  Widget _buildTextInputBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => setState(() => _showTextInput = false),
            icon: const Icon(Icons.mic_outlined, color: Colors.white),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _textController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  border: InputBorder.none,
                ),
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendTextMessage(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _sendTextMessage(context),
            icon: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceControls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Recording indicator (shown during recording)
          if (_isRecording)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mic, color: Colors.red.shade600, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Recording...',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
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
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSmallButton(
                _showTextInput ? Icons.mic_outlined : Icons.keyboard_outlined,
                () => setState(() => _showTextInput = !_showTextInput),
              ),
              GestureDetector(
                onTap: _toggleRecording,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: _isRecording ? Colors.red : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isRecording ? Colors.red : Colors.white)
                            .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    size: 45,
                    color: _isRecording ? Colors.white : Colors.indigo,
                  ),
                ),
              ),
              _buildSmallButton(
                _isMuted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
                () {
                  setState(() => _isMuted = !_isMuted);
                  _audioPlayer.setVolume(_isMuted ? 0.0 : 1.0);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
