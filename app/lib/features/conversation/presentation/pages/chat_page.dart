import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/brand_theme.dart';
import '../../../../core/widgets/bouncy_tap.dart';
import '../../../../core/audio/pcm_stream_player.dart';
import '../../../../core/audio/pipelined_tts_controller.dart';
import '../../../../core/audio/progressive_tts_playback.dart';
import '../../../../core/audio/silence_detector.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/storage/audio_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../injection_container.dart';
import '../../data/repositories/voice_config_repository.dart';
import '../../data/datasources/conversation_local_data_source.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/voice_turn_response.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';
import '../widgets/read_along_text.dart';
import '../../../characters/domain/entities/character.dart';

/// Immersive, voice-first chat screen for student experience
class ChatPage extends StatefulWidget {
  final String childId;
  final Character character;
  final String? existingSessionId;
  final String? trackId;

  const ChatPage({
    Key? key,
    required this.childId,
    required this.character,
    this.existingSessionId,
    this.trackId,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const int _maxRecordingDurationMs = 60000; // 60 seconds
  static const int _timerUpdateIntervalMs = 100;

  static const int _amplitudeIntervalMs = 200;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final SilenceDetector _silenceDetector = SilenceDetector();
  late AudioStorageService _audioStorage;
  StreamSubscription? _amplitudeSubscription;

  bool _isRecording = false;
  bool _isRecordButtonPending = false;
  bool _isStopping = false;
  bool _isSending = false;
  double _currentAmplitude = -40.0;
  bool _showTextInput = false;
  bool _isMuted = false;
  int _recordingElapsedMs = 0;
  Timer? _recordingTimer;
  Timer? _voiceResponseTimeout;
  String _currentRecordingPath = '';
  bool _waitingForVoiceResponse = false;
  String? _pendingVoiceMessageId;
  final TextEditingController _textController = TextEditingController();
  late final ConversationBloc _conversationBloc;
  late final ConversationLocalDataSource _conversationLocalDataSource;
  int? _lastDisplayedMessageIndex;
  bool _lastDisplayedMessageIndexLoaded = false;
  PcmStreamPlayer? _activePcmPlayer;
  PipelinedTtsController? _pipelinedTts;
  VoiceConfig? _voiceConfig;
  String? _lastBuildLogSignature;
  DateTime? _lastBuildLogAt;
  int _recordTapSeq = 0;
  bool? _lastRecordingUiActiveLogged;
  bool _pttPointerDown = false;
  bool _pttReleaseRequestedWhileStarting = false;
  Future<void>? _prewarmFuture;

  // Animations
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _recordingPulseController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioStorage = sl<AudioStorageService>();
    _conversationBloc = sl<ConversationBloc>();
    _conversationLocalDataSource = sl<ConversationLocalDataSource>();

    // Resume existing session or create new one
    if (widget.existingSessionId != null) {
      _loadLastDisplayedMessageIndex(widget.existingSessionId!);
      _conversationBloc.add(ConversationEvent.resumeSession(
        sessionId: widget.existingSessionId!,
        childId: widget.childId,
        characterId: widget.character.id,
      ));
    } else {
      // For new sessions, no saved index to load - mark as loaded immediately
      _lastDisplayedMessageIndexLoaded = true;
      _conversationBloc.add(ConversationEvent.createSession(
        childId: widget.childId,
        characterId: widget.character.id,
        trackId: widget.trackId,
      ));
    }

    // Load voice config to enable streaming TTS
    _loadVoiceConfig();
    unawaited(
      Future<void>.delayed(
        const Duration(milliseconds: 600),
        () => _prewarmRecorder(reason: 'init'),
      ),
    );

    // Pulse animation for avatar
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Faster pulse for recording button
    _recordingPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _amplitudeSubscription?.cancel();
    _recordingTimer?.cancel();
    _voiceResponseTimeout?.cancel();
    _textController.dispose();

    // Dispose TTS and audio resources gracefully
    _pipelinedTts?.dispose();
    _pipelinedTts = null;
    _activePcmPlayer?.dispose();
    _activePcmPlayer = null;

    // Stop and dispose audio player
    unawaited(_audioPlayer.stop());
    _audioPlayer.dispose();

    // Stop and dispose recorder
    unawaited(_recorder.stop());
    _recorder.dispose();

    // Close conversation bloc
    _conversationBloc.close();

    // Dispose animation controllers
    _pulseController.dispose();
    _recordingPulseController.dispose();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _pulseController.stop();
      _recordingPulseController.stop();
      unawaited(_audioPlayer.stop());
      return;
    }

    if (state == AppLifecycleState.resumed) {
      _pulseController.repeat(reverse: true);
      if (_isRecording) {
        _recordingPulseController.repeat(reverse: true);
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

  /// Begin press-to-talk recording on press down.
  Future<void> _beginPressToTalk() async {
    if (_isRecording || _isRecordButtonPending || _isStopping) return;
    final tapId = ++_recordTapSeq;
    final tapAt = DateTime.now();
    AppLogger.i(
      '🎙️ MicTap#$tapId: entered toggle '
      '(isRecording=$_isRecording, pending=$_isRecordButtonPending, isStopping=$_isStopping)',
    );

    HapticFeedback.lightImpact();
    _pttReleaseRequestedWhileStarting = false;
    setState(() => _isRecordButtonPending = true);
    _recordingPulseController.repeat(reverse: true);
    AppLogger.i('🎙️ MicTap#$tapId: pending=true set in UI');
    await _startRecording(tapId: tapId, tapAt: tapAt);
  }

  /// End press-to-talk recording on release/cancel.
  Future<void> _endPressToTalk() async {
    if (_isRecordButtonPending && !_isRecording) {
      // Recorder start is in-flight; stop as soon as it becomes active.
      _pttReleaseRequestedWhileStarting = true;
      AppLogger.i('🎙️ PTT: release while start pending, will stop after start');
      return;
    }

    if (!_isRecording || _isStopping) return;
    final tapId = ++_recordTapSeq;
    final tapAt = DateTime.now();
    setState(() => _isRecordButtonPending = true);
    AppLogger.i('🎙️ MicTap#$tapId: stop requested on press release');
    try {
      await _stopRecording();
    } finally {
      if (mounted) {
        setState(() => _isRecordButtonPending = false);
      } else {
        _isRecordButtonPending = false;
      }
      AppLogger.i(
        '🎙️ MicTap#$tapId: stop flow finished in '
        '${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );
    }
  }

  /// Start voice recording
  Future<void> _startRecording({
    required int tapId,
    required DateTime tapAt,
  }) async {
    try {
      if (_prewarmFuture != null) {
        AppLogger.i('🎙️ MicTap#$tapId: waiting for recorder prewarm');
        await _prewarmFuture;
      }
      AppLogger.i('🎙️ MicTap#$tapId: startRecording begin');
      // Interruption: stop existing audio if character is talking
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      }
      if (_pipelinedTts != null) {
        await _pipelinedTts!.dispose();
        _pipelinedTts = null;
      }
      if (_activePcmPlayer != null) {
        await _activePcmPlayer!.dispose();
        _activePcmPlayer = null;
      }

      final hasPermission = await _recorder.hasPermission();
      AppLogger.i(
        '🎙️ MicTap#$tapId: hasPermission=$hasPermission '
        'at +${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );
      if (!hasPermission) {
        if (mounted) {
          setState(() => _isRecordButtonPending = false);
        } else {
          _isRecordButtonPending = false;
        }
        _recordingPulseController.stop();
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
      AppLogger.i(
        '🎙️ MicTap#$tapId: invoking recorder.start '
        'at +${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          bitRate: 64000,
        ),
        path: _currentRecordingPath,
      );
      AppLogger.i(
        '🎙️ MicTap#$tapId: recorder.start returned '
        'at +${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );

      // Haptic confirmation
      HapticFeedback.mediumImpact();

      setState(() {
        _isRecording = true;
        _isRecordButtonPending = false;
        _currentAmplitude = -40.0;
      });
      AppLogger.i(
        '🎙️ MicTap#$tapId: setState recording=true '
        'at +${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );
      _recordingPulseController.repeat(reverse: true);
      _startRecordingTimer();

      // Voice activity detection via amplitude stream
      _silenceDetector.reset();
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = _recorder
          .onAmplitudeChanged(
              const Duration(milliseconds: _amplitudeIntervalMs))
          .listen((amp) {
        if (!mounted) return;
        setState(() {
          _currentAmplitude = amp.current;
        });
        _silenceDetector.update(amp.current,
            sampleIntervalMs: _amplitudeIntervalMs);
        if (_silenceDetector.shouldAutoStop) {
          AppLogger.i('ChatPage: Auto-stopping after silence');
          _stopRecording();
        }
      });

      AppLogger.i('ChatPage: Started recording to $_currentRecordingPath');
      if (_pttReleaseRequestedWhileStarting) {
        _pttReleaseRequestedWhileStarting = false;
        AppLogger.i('🎙️ PTT: auto-stopping immediately after delayed start');
        unawaited(_endPressToTalk());
      }
    } catch (e) {
      AppLogger.e('ChatPage: Error starting recording', e);
      AppLogger.e(
        '🎙️ MicTap#$tapId: startRecording failed '
        'at +${DateTime.now().difference(tapAt).inMilliseconds}ms',
      );
      if (mounted) {
        setState(() {
          _isRecording = false;
          _isRecordButtonPending = false;
        });
      } else {
        _isRecording = false;
        _isRecordButtonPending = false;
      }
      _recordingPulseController.stop();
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
  Future<void> _stopRecording() async {
    if (!_isRecording || _isStopping) return;
    _isStopping = true;
    try {
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;

      final sessionId = _conversationBloc.state.sessionId;
      if (sessionId == null) {
        AppLogger.w('ChatPage: No active session, discarding recording');
        _stopRecordingTimer();
        await _recorder.stop();
        _deleteRecordingFile();
        if (mounted) {
          setState(() => _isRecording = false);
          _recordingPulseController.stop();
        }
        return;
      }

      _stopRecordingTimer();
      final path = await _recorder.stop();

      // Haptic confirmation
      HapticFeedback.mediumImpact();

      setState(() {
        _isRecording = false;
        _isRecordButtonPending = false;
        _currentAmplitude = -40.0;
      });
      _recordingPulseController.stop();

      if (path != null && _currentRecordingPath.isNotEmpty) {
        // Discard recording if no meaningful speech was detected
        if (!_silenceDetector.speechDetected) {
          AppLogger.i('ChatPage: No speech detected, discarding recording');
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

        AppLogger.i('ChatPage: Stopped recording, sending voice message');
        await _sendVoiceMessage(sessionId, _currentRecordingPath);
      } else {
        AppLogger.w('ChatPage: Recording stopped but no file path');
      }
    } catch (e) {
      AppLogger.e('ChatPage: Error stopping recording', e);
      setState(() {
        _isRecording = false;
        _isRecordButtonPending = false;
      });
      _recordingPulseController.stop();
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
  Future<void> _sendVoiceMessage(String sessionId, String recordingPath) async {
    if (mounted) setState(() => _isSending = true);
    try {
      final state = _conversationBloc.state;
      final childId = state.childId;

      if (childId == null) {
        if (mounted) setState(() => _isSending = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No child session')),
          );
        }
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

      final repository = sl<ConversationRepository>();
      final useAudioPassthrough =
          _voiceConfig?.shouldUseAudioPassthrough ?? false;

      if (useAudioPassthrough) {
        AppLogger.i('ChatPage: Sending voice via backend audio passthrough');
        _voiceResponseTimeout?.cancel();
        _waitingForVoiceResponse = false;
        _pendingVoiceMessageId = null;

        final passthroughStart = DateTime.now();
        final voiceResult = await repository.sendVoiceTurn(
          sessionId: sessionId,
          childId: childId,
          filePath: recordingPath,
        );
        final voiceResponse = voiceResult.fold(
          (failure) => throw Exception(failure.message),
          (response) => response,
        );

        final passthroughElapsed = DateTime.now().difference(passthroughStart);
        final transcriptPreview = voiceResponse.transcript.substring(
          0,
          math.min(50, voiceResponse.transcript.length),
        );
        AppLogger.i(
          '🎤 Audio Passthrough (Flutter): ${passthroughElapsed.inMilliseconds}ms | '
          'transcript="$transcriptPreview", '
          'response_len=${voiceResponse.responseText.length} chars',
        );

        _conversationBloc.add(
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

        if (voiceResponse.responseText.isNotEmpty) {
          await _synthesizeAndPlayTTS(
            voiceResponse.responseText,
            sessionId,
            messageId,
            voice: widget.character.voiceId,
          );
        }
        if (mounted) setState(() => _isSending = false);
      } else {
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

        final wsMessageId = DateTime.now().microsecondsSinceEpoch.toString();
        _pendingVoiceMessageId = wsMessageId;
        _waitingForVoiceResponse = true;
        _startVoiceResponseTimeout(wsMessageId);

        _conversationBloc.add(
          ConversationEvent.sendMessage(
            message: transcript,
            messageId: wsMessageId,
          ),
        );
      }

      _deleteRecordingFile();
    } catch (e) {
      if (mounted) setState(() => _isSending = false);
      _waitingForVoiceResponse = false;
      _pendingVoiceMessageId = null;
      _voiceResponseTimeout?.cancel();
      _pipelinedTts?.dispose();
      _pipelinedTts = null;
      _deleteRecordingFile();
      AppLogger.e('ChatPage: Error sending voice message', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending voice message: $e')),
        );
      }
    } finally {
      unawaited(_prewarmRecorder(reason: 'post_send'));
    }
  }

  void _startVoiceResponseTimeout(String expectedMessageId) {
    _voiceResponseTimeout?.cancel();
    _voiceResponseTimeout = Timer(const Duration(seconds: 30), () {
      if (_waitingForVoiceResponse &&
          _pendingVoiceMessageId == expectedMessageId) {
        _waitingForVoiceResponse = false;
        _pendingVoiceMessageId = null;
        _pipelinedTts?.dispose();
        _pipelinedTts = null;
        if (mounted)
          setState(() {
            _isSending = false;
            _activePcmPlayer = null;
          });
        AppLogger.w('ChatPage: Voice response timeout after 30s');
      }
    });
  }

  Future<void> _loadVoiceConfig() async {
    try {
      final repo = sl<VoiceConfigRepository>();
      final config = await repo.getVoiceConfig();
      _voiceConfig = config;
      sl<TTSService>().updateStreamingAvailability(
        config.shouldUseStreamingTts,
      );
      AppLogger.i(
          'ChatPage: Voice config loaded, streaming TTS: ${config.shouldUseStreamingTts}');
    } catch (e) {
      AppLogger.w('ChatPage: Failed to load voice config, using HTTP TTS: $e');
    }
  }

  Future<void> _synthesizeAndPlayTTS(
    String text,
    String sessionId,
    String sourceMessageId, {
    String? voice,
  }) async {
    try {
      final ttsService = sl<TTSService>();
      // Dispose previous PCM player before starting a new one.
      _activePcmPlayer?.dispose();
      _activePcmPlayer = null;

      final playbackResult = await ProgressiveTtsPlayback.play(
        ttsService: ttsService,
        audioPlayer: _audioPlayer,
        text: text,
        muted: _isMuted,
        voice: voice,
        characterId: widget.character.id,
        onAlignment: (rawAlignment) {
          final alignment = _toWordAlignment(rawAlignment);
          if (alignment != null) {
            _conversationBloc.add(
              ConversationEvent.applyAlignment(
                sourceMessageId: sourceMessageId,
                alignment: alignment,
              ),
            );
          }
        },
        onPcmPlayerReady: (player) {
          if (mounted) {
            setState(() => _activePcmPlayer = player);
          }
        },
      );

      if (playbackResult.audioBytes.isEmpty) return;

      final tempDir = await getTemporaryDirectory();
      final messageId = DateTime.now().millisecondsSinceEpoch.toString();
      final extension = playbackResult.audioFormat == 'mp3' ? 'mp3' : 'wav';
      final ttsPath = '${tempDir.path}/tts_$messageId.$extension';
      final ttsFile = File(ttsPath);
      await ttsFile.writeAsBytes(playbackResult.audioBytes, flush: true);
      await _audioStorage.saveAudio(ttsFile, sessionId, 'tts_$messageId');
    } catch (e) {
      AppLogger.e('ChatPage: TTS playback failed', e);
    } finally {
      unawaited(_prewarmRecorder(reason: 'post_tts_batch'));
    }
  }

  /// Complete a pipelined TTS session: wait for playback drain, persist audio,
  /// then dispose the controller. Falls back to batch TTS if pipelined
  /// produced no audio.
  Future<void> _completePipelinedTts(
    String finalText,
    String sessionId,
    String sourceMessageId,
  ) async {
    final controller = _pipelinedTts;
    _pipelinedTts = null;
    if (controller == null) return;

    try {
      final result = await controller.onComplete(finalText);

      if (result != null && result.audioBytes.isNotEmpty) {
        // Persist audio to storage
        final tempDir = await getTemporaryDirectory();
        final messageId = DateTime.now().millisecondsSinceEpoch.toString();
        final extension = result.audioFormat == 'mp3' ? 'mp3' : 'wav';
        final ttsPath = '${tempDir.path}/tts_$messageId.$extension';
        final ttsFile = File(ttsPath);
        await ttsFile.writeAsBytes(result.audioBytes, flush: true);
        await _audioStorage.saveAudio(ttsFile, sessionId, 'tts_$messageId');
        AppLogger.i(
            'ChatPage: Pipelined TTS audio saved (${result.audioBytes.length} bytes)');
      } else {
        // Pipelined path produced no audio — fall back to batch TTS
        AppLogger.w(
            'ChatPage: Pipelined TTS produced no audio, falling back to batch');
        _synthesizeAndPlayTTS(
          finalText,
          sessionId,
          sourceMessageId,
          voice: widget.character.voiceId,
        );
      }
    } catch (e) {
      AppLogger.e(
          'ChatPage: Pipelined TTS completion failed, falling back to batch',
          e);
      _synthesizeAndPlayTTS(
        finalText,
        sessionId,
        sourceMessageId,
        voice: widget.character.voiceId,
      );
    } finally {
      if (mounted) {
        setState(() => _activePcmPlayer = null);
      }
      await controller.dispose();
      unawaited(_prewarmRecorder(reason: 'post_tts_pipelined'));
    }
  }

  Future<void> _prewarmRecorder({required String reason}) async {
    if (_prewarmFuture != null) {
      return _prewarmFuture;
    }
    _prewarmFuture = _doPrewarmRecorder(reason: reason);
    try {
      await _prewarmFuture;
    } finally {
      _prewarmFuture = null;
    }
  }

  Future<void> _doPrewarmRecorder({required String reason}) async {
    if (!mounted || _isRecording || _isStopping) return;
    if (_audioPlayer.playing) return;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) return;

      final tempDir = await getTemporaryDirectory();
      final warmPath =
          '${tempDir.path}/warmup_${DateTime.now().millisecondsSinceEpoch}.m4a';

      final startedAt = DateTime.now();
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          bitRate: 64000,
        ),
        path: warmPath,
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await _recorder.stop();
      try {
        await File(warmPath).delete();
      } catch (_) {}
      AppLogger.i(
        '🎙️ Recorder prewarm ($reason) took '
        '${DateTime.now().difference(startedAt).inMilliseconds}ms',
      );
    } catch (e) {
      AppLogger.w('🎙️ Recorder prewarm failed ($reason): $e');
    }
  }

  WordAlignment? _toWordAlignment(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final words =
        (raw['words'] as List<dynamic>?)?.map((e) => e.toString()).toList();
    final starts = (raw['start_times_ms'] as List<dynamic>?)
        ?.map((e) => (e as num).toInt())
        .toList();
    final ends = (raw['end_times_ms'] as List<dynamic>?)
        ?.map((e) => (e as num).toInt())
        .toList();
    if (words == null || starts == null || ends == null) return null;
    if (words.isEmpty ||
        starts.length != words.length ||
        ends.length != words.length) {
      return null;
    }
    return WordAlignment(words: words, startTimesMs: starts, endTimesMs: ends);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _conversationBloc,
      child: WillPopScope(
        onWillPop: () async {
          _exitImmersive(context);
          return false;
        },
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _primaryColor(widget.character),
                  _secondaryColor(widget.character),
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
                        _syncLastDisplayedMessageIndex(state);
                        state.maybeWhen(
                          streaming: (sessionId, _, __, streamingText, ___) {
                            AppLogger.i(
                              'ChatPage TTS: streaming callback — '
                              'waitingForVoice=$_waitingForVoiceResponse, '
                              'pendingId=$_pendingVoiceMessageId, '
                              'textLen=${streamingText.length}, '
                              'pipelinedTts=${_pipelinedTts != null}',
                            );
                            if (_waitingForVoiceResponse &&
                                streamingText.isNotEmpty) {
                              if (_pendingVoiceMessageId != null) {
                                _startVoiceResponseTimeout(
                                  _pendingVoiceMessageId!,
                                );
                              }
                              // Create fresh pipelined TTS controller on
                              // first streaming text. Dispose any stale one
                              // from a previous interaction to avoid reusing
                              // its _sentLength / TTS session.
                              if (_pipelinedTts == null) {
                                _pipelinedTts = PipelinedTtsController(
                                  voiceConfigRepo: sl<VoiceConfigRepository>(),
                                  characterId: widget.character.id,
                                  muted: _isMuted,
                                  onAlignment: (rawAlignment) {
                                    final alignment =
                                        _toWordAlignment(rawAlignment);
                                    if (alignment != null &&
                                        _pendingVoiceMessageId != null) {
                                      _conversationBloc.add(
                                        ConversationEvent.applyAlignment(
                                          sourceMessageId:
                                              _pendingVoiceMessageId!,
                                          alignment: alignment,
                                        ),
                                      );
                                    }
                                  },
                                  onPcmPlayerReady: (player) {
                                    if (mounted) {
                                      setState(() => _activePcmPlayer = player);
                                    }
                                  },
                                );
                              }
                              _pipelinedTts!.onTextUpdate(streamingText);
                            }
                          },
                          messageSuccess: (sessionId, _, __, lastResponse,
                              sourceMessageId) {
                            AppLogger.i(
                              'ChatPage TTS: messageSuccess callback — '
                              'waitingForVoice=$_waitingForVoiceResponse, '
                              'pendingId=$_pendingVoiceMessageId, '
                              'sourceMessageId=$sourceMessageId, '
                              'idsMatch=${sourceMessageId == _pendingVoiceMessageId}, '
                              'hasResponse=${lastResponse != null}, '
                              'responseText=${lastResponse?.responseText.length ?? 0} chars, '
                              'pipelinedTts=${_pipelinedTts != null}, '
                              'pipelinedFailed=${_pipelinedTts?.failed}',
                            );
                            if (_waitingForVoiceResponse) {
                              if (sourceMessageId != null &&
                                  sourceMessageId == _pendingVoiceMessageId &&
                                  lastResponse != null &&
                                  lastResponse.responseText.isNotEmpty) {
                                _voiceResponseTimeout?.cancel();
                                _waitingForVoiceResponse = false;
                                _pendingVoiceMessageId = null;
                                if (mounted) setState(() => _isSending = false);

                                if (_pipelinedTts != null &&
                                    !_pipelinedTts!.failed) {
                                  // Complete pipelined TTS with final text, persist audio
                                  _completePipelinedTts(
                                    lastResponse.responseText,
                                    sessionId,
                                    sourceMessageId,
                                  );
                                } else {
                                  // No pipelined TTS or it failed — fall back to batch
                                  final failedController = _pipelinedTts;
                                  _pipelinedTts = null;
                                  if (mounted)
                                    setState(() => _activePcmPlayer = null);
                                  failedController?.dispose();
                                  _synthesizeAndPlayTTS(
                                    lastResponse.responseText,
                                    sessionId,
                                    sourceMessageId,
                                    voice: widget.character.voiceId,
                                  );
                                }
                              } else {
                                if (!(_voiceResponseTimeout?.isActive ??
                                        false) &&
                                    _pendingVoiceMessageId != null) {
                                  _startVoiceResponseTimeout(
                                      _pendingVoiceMessageId!);
                                }
                              }
                            }
                          },
                          error: (message, _, __, ___) {
                            if (_waitingForVoiceResponse) {
                              _voiceResponseTimeout?.cancel();
                              _waitingForVoiceResponse = false;
                              _pendingVoiceMessageId = null;
                              if (mounted)
                                setState(() {
                                  _isSending = false;
                                  _activePcmPlayer = null;
                                });
                              _pipelinedTts?.dispose();
                              _pipelinedTts = null;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          },
                          orElse: () {},
                        );
                      },
                      builder: (context, state) {
                        try {
                          final messages = state.messages ?? [];

                          final streamingText = state.maybeWhen(
                            streaming: (_, __, ___, text, ____) => text,
                            orElse: () => null,
                          );

                          final isLoading = state.isLoading;
                          _logBuildState(
                            state,
                            messages,
                            streamingText,
                            isLoading,
                          );

                          return _buildImmersiveContent(
                            context,
                            character: widget.character,
                            messages: messages,
                            streamingText: streamingText,
                            isLoading: isLoading,
                          );
                        } catch (e, stack) {
                          AppLogger.e('ChatPage: Error in builder', e, stack);
                          return Center(
                            child: Text(
                              'Something went wrong. Reconnecting...',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }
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
      ),
    );
  }

  void _exitImmersive(BuildContext context) {
    // Pass childId and trackId to preserve track context when returning to character selection
    context.go(
      AppRouter.characterSelection,
      extra: {
        'childId': widget.childId,
        if (widget.trackId != null) 'trackId': widget.trackId,
      },
    );
  }

  Future<void> _loadLastDisplayedMessageIndex(String sessionId) async {
    try {
      final savedIndex = await _conversationLocalDataSource
          .getLastDisplayedMessageIndex(sessionId);
      if (!mounted) return;
      setState(() {
        _lastDisplayedMessageIndex = savedIndex;
        _lastDisplayedMessageIndexLoaded = true;
      });
      _syncLastDisplayedMessageIndex(_conversationBloc.state);
    } catch (e) {
      AppLogger.w('ChatPage: Failed to load last displayed message index: $e');
      // Even on error, mark as loaded so sync can proceed
      if (mounted) {
        setState(() => _lastDisplayedMessageIndexLoaded = true);
        _syncLastDisplayedMessageIndex(_conversationBloc.state);
      }
    }
  }

  Future<void> _persistLastDisplayedMessageIndex(
    String sessionId,
    int index,
  ) async {
    try {
      await _conversationLocalDataSource.cacheLastDisplayedMessageIndex(
          sessionId, index);
    } catch (e) {
      AppLogger.w('ChatPage: Failed to save last displayed message index: $e');
    }
  }

  void _syncLastDisplayedMessageIndex(ConversationState state) {
    final sessionId = state.sessionId;
    final messages = state.messages ?? const <Message>[];
    if (sessionId == null || messages.isEmpty) return;

    // Guard: Don't sync until the saved index has been loaded (prevents race condition)
    if (!_lastDisplayedMessageIndexLoaded) return;

    final assistantMessages =
        messages.where((m) => m.role == MessageRole.assistant).toList();
    if (assistantMessages.isEmpty) return;

    final latestAssistantIndex = assistantMessages.length - 1;

    // Advance to latest message when not streaming (message complete)
    // Only preserve saved index on initial load or when explicitly navigated
    final isStreaming = state.maybeWhen(
      streaming: (_, __, ___, ____, _____) => true,
      orElse: () => false,
    );

    final shouldAdvanceToLatest = !isStreaming &&
        _lastDisplayedMessageIndex != null &&
        _lastDisplayedMessageIndex! < latestAssistantIndex;

    final boundedIndex = shouldAdvanceToLatest
        ? latestAssistantIndex
        : ((_lastDisplayedMessageIndex != null &&
                _lastDisplayedMessageIndex! >= 0 &&
                _lastDisplayedMessageIndex! <= latestAssistantIndex)
            ? _lastDisplayedMessageIndex!
            : latestAssistantIndex);

    if (_lastDisplayedMessageIndex != boundedIndex) {
      _lastDisplayedMessageIndex = boundedIndex;
      _persistLastDisplayedMessageIndex(sessionId, boundedIndex);
    }
  }

  Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final normalized = hex.replaceAll('#', '');
    if (normalized.length != 6) return fallback;
    final value = int.tryParse('FF$normalized', radix: 16);
    return value == null ? fallback : Color(value);
  }

  Color _primaryColor(Character character) {
    return _parseHexColor(character.uiPrimaryColor, Colors.indigo.shade900);
  }

  Color _secondaryColor(Character character) {
    return _parseHexColor(character.uiSecondaryColor, Colors.indigo.shade800);
  }

  void _logBuildState(
    ConversationState state,
    List<Message> messages,
    String? streamingText,
    bool isLoading,
  ) {
    final signature =
        '${state.runtimeType}|${messages.length}|${streamingText?.length}|$isLoading';
    final now = DateTime.now();
    final shouldLog = _lastBuildLogSignature != signature ||
        _lastBuildLogAt == null ||
        now.difference(_lastBuildLogAt!).inSeconds >= 2;
    if (!shouldLog) return;

    _lastBuildLogSignature = signature;
    _lastBuildLogAt = now;
    AppLogger.d('ChatPage: Building with state: ${state.runtimeType}');
    AppLogger.d(
      'ChatPage: messages count=${messages.length}, '
      'streamingText length=${streamingText?.length}, isLoading=$isLoading',
    );
  }

  Widget _buildHeader(BuildContext context, Character character) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => _exitImmersive(context),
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
            onPressed: () => _showSessionSettings(context),
          ),
        ],
      ),
    );
  }

  void _showSessionSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Adventure Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _primaryColor(widget.character),
              ),
            ),
            const SizedBox(height: 32),
            _buildSettingsAction(
              icon: Icons.refresh_rounded,
              label: 'Restart Adventure',
              color: BrandTheme.primaryPurple,
              onTap: () {
                Navigator.pop(context);
                _conversationBloc.add(ConversationEvent.createSession(
                  childId: widget.childId,
                  characterId: widget.character.id,
                  trackId: widget.trackId,
                ));
              },
            ),
            const SizedBox(height: 16),
            _buildSettingsAction(
              icon: Icons.exit_to_app_rounded,
              label: 'Exit to Map',
              color: Colors.redAccent,
              onTap: () {
                Navigator.pop(context);
                _exitImmersive(context);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5)),
          ],
        ),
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
    String messageToDisplay = streamingText ?? '';
    Message? messageToDisplayObj;

    if (messageToDisplay.isEmpty) {
      final assistantMessages =
          messages.where((m) => m.role == MessageRole.assistant).toList();
      if (assistantMessages.isNotEmpty) {
        final latestAssistantIndex = assistantMessages.length - 1;
        final selectedIndex = (_lastDisplayedMessageIndex != null &&
                _lastDisplayedMessageIndex! >= 0 &&
                _lastDisplayedMessageIndex! <= latestAssistantIndex)
            ? _lastDisplayedMessageIndex!
            : latestAssistantIndex;
        messageToDisplayObj = assistantMessages[selectedIndex];
        messageToDisplay = messageToDisplayObj.content;
      }
    }

    // Ensure we never pass an empty string to ValueKey
    if (messageToDisplay.isEmpty) {
      messageToDisplay = character.greetingMessage;
    }

    final isTalking =
        (streamingText != null && streamingText.isNotEmpty) || isLoading;
    final isThinking = (isLoading || _isSending) &&
        (streamingText == null || streamingText.isEmpty);
    final displayKey = isThinking ? 'thinking' : messageToDisplay;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 1),
        // ... (Character Avatar code)
        // Character Avatar with Pulsing Glow and Voice Orb
        Stack(
          alignment: Alignment.center,
          children: [
            // Voice Orb (shown when recording)
            if (_isRecording)
              AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width:
                    220 + (120 * ((_currentAmplitude + 60).clamp(0, 60) / 60)),
                height:
                    220 + (120 * ((_currentAmplitude + 60).clamp(0, 60) / 60)),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.3),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),

            // Character Avatar
            ScaleTransition(
              scale: _pulseAnimation,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Glow effect that pulses
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: isTalking
                                  ? Colors.white.withOpacity(0.5)
                                  : Colors.white.withOpacity(0.2),
                              blurRadius:
                                  isTalking ? 80 * _pulseAnimation.value : 40,
                              spreadRadius:
                                  isTalking ? 30 * _pulseAnimation.value : 10,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.9),
                        width: 8,
                      ),
                    ),
                    child: ClipOval(
                      child: (character.avatarUrl != null &&
                              character.avatarUrl!.isNotEmpty)
                          ? Image.network(
                              character.avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.person,
                                      size: 100, color: Colors.grey),
                            )
                          : const Icon(Icons.person,
                              size: 100, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 48),
        // Playful Speech Bubble with pop-in animation
        Flexible(
          flex: 3,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(displayKey),
            tween: Tween<double>(begin: 0.8, end: 1.0),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(
                  opacity: ((value - 0.8) / 0.2).clamp(0.0, 1.0),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Bubble Tail
                  Positioned(
                    top: -15,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Transform.rotate(
                        angle: 0.785, // 45 degrees
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(
                          BrandTheme.cornerRadiusLarge + 8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            child: isThinking
                                ? Text(
                                    'Thinking...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 22,
                                      color: _primaryColor(character),
                                      fontWeight: FontWeight.w900,
                                      height: 1.3,
                                    ),
                                  )
                                : (messageToDisplayObj != null
                                    ? ReadAlongText(
                                        message: messageToDisplayObj,
                                        positionStream:
                                            _activePcmPlayer?.positionStream ??
                                                _audioPlayer.positionStream,
                                        style: TextStyle(
                                          fontSize: 22,
                                          color: _primaryColor(character),
                                          fontWeight: FontWeight.w900,
                                          height: 1.3,
                                        ),
                                        highlightStyle: TextStyle(
                                          fontSize: 22,
                                          color: BrandTheme.primaryPurple,
                                          backgroundColor: BrandTheme
                                              .accentYellow
                                              .withOpacity(0.3),
                                          fontWeight: FontWeight.w900,
                                          height: 1.3,
                                        ),
                                      )
                                    : Text(
                                        messageToDisplay,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 22,
                                          color: _primaryColor(character),
                                          fontWeight: FontWeight.w900,
                                          height: 1.3,
                                        ),
                                      )),
                          ),
                        ),
                        if (isThinking)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                3,
                                (index) => AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    final delay = index * 0.2;
                                    final value = (math.sin(
                                                (_pulseController.value *
                                                        2 *
                                                        math.pi) -
                                                    (delay * math.pi)) +
                                            1) /
                                        2;
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: _primaryColor(character)
                                            .withOpacity((0.3 + (0.7 * value))
                                                .clamp(0.0, 1.0)),
                                        shape: BoxShape.circle,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(flex: 1),
      ],
    );
  }

  void _sendTextMessage(BuildContext context) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _conversationBloc.add(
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
    final recordingUiActive = _isRecording || _isRecordButtonPending;
    if (_lastRecordingUiActiveLogged != recordingUiActive) {
      _lastRecordingUiActiveLogged = recordingUiActive;
      AppLogger.i(
        '🎙️ MicUI: recordingUiActive=$recordingUiActive '
        '(isRecording=$_isRecording, pending=$_isRecordButtonPending)',
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Recording indicator (shown during recording)
          if (recordingUiActive)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isRecording
                              ? Icons.mic_rounded
                              : Icons.hourglass_top_rounded,
                          color: Colors.red,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _isRecording ? 'LISTENING...' : 'STARTING...',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            _formatDuration(_recordingElapsedMs),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSmallButton(
                _showTextInput ? Icons.mic_rounded : Icons.keyboard_rounded,
                () => setState(() => _showTextInput = !_showTextInput),
              ),
              BouncyTap(
                onPressStart: () {
                  if (_pttPointerDown) return;
                  _pttPointerDown = true;
                  unawaited(_beginPressToTalk());
                },
                onPressEnd: () {
                  if (!_pttPointerDown) return;
                  _pttPointerDown = false;
                  unawaited(_endPressToTalk());
                },
                child: AnimatedBuilder(
                  animation: _recordingPulseController,
                  builder: (context, child) {
                    final scale = recordingUiActive
                        ? 1.0 + (0.1 * _recordingPulseController.value)
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: recordingUiActive ? Colors.red : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (recordingUiActive ? Colors.red : Colors.white)
                                  .withOpacity(0.4),
                              blurRadius: recordingUiActive ? 40 : 25,
                              spreadRadius: recordingUiActive ? 15 : 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          recordingUiActive
                              ? (_isRecording
                                  ? Icons.stop_rounded
                                  : Icons.hourglass_top_rounded)
                              : Icons.mic_rounded,
                          size: 65,
                          color: recordingUiActive
                              ? Colors.white
                              : _primaryColor(widget.character),
                        ),
                      ),
                    );
                  },
                ),
              ),
              _buildSmallButton(
                _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                () {
                  if (!mounted) return;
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
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
