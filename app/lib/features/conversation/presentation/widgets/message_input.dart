import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../../../injection_container.dart';
import '../../domain/usecases/send_voice_turn.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';

/// Message input field with send button
class MessageInput extends StatefulWidget {
  const MessageInput({Key? key}) : super(key: key);

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final Record _recorder = Record();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _sendMessage(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<ConversationBloc>().add(
          ConversationEvent.sendMessage(message: text),
        );

    _controller.clear();
    _focusNode.requestFocus();
  }

  Future<void> _toggleRecording(BuildContext context, ConversationState state) async {
    if (_isRecording) {
      final path = await _recorder.stop();
      setState(() => _isRecording = false);
      if (path != null) {
        await _sendVoiceMessage(context, state, path);
      }
      return;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission denied')),
      );
      return;
    }

    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 16000,
        bitRate: 64000,
      ),
      path: filePath,
    );
    setState(() => _isRecording = true);
  }

  Future<void> _sendVoiceMessage(
    BuildContext context,
    ConversationState state,
    String filePath,
  ) async {
    final sessionId = state.sessionId;
    final childId = state.childId;
    if (sessionId == null || childId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active session')),
      );
      return;
    }

    final useCase = sl<SendVoiceTurnUseCase>();
    final result = await useCase(SendVoiceTurnParams(
      sessionId: sessionId,
      childId: childId,
      filePath: filePath,
    ));

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      (response) async {
        // Update UI with transcript + response text.
        context.read<ConversationBloc>().add(
              ConversationEvent.voiceResponseReceived(
                transcript: response.transcript,
                responseText: response.responseText,
              ),
            );

        // Play audio if available.
        if (response.audioBase64 != null && response.audioBase64!.isNotEmpty) {
          final bytes = base64Decode(response.audioBase64!);
          final tempDir = await getTemporaryDirectory();
          final outPath = '${tempDir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.wav';
          final file = File(outPath);
          await file.writeAsBytes(bytes, flush: true);
          await _audioPlayer.setFilePath(outPath);
          await _audioPlayer.play();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        final isLoading = state.isLoading || state.isStreaming;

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
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    enabled: !isLoading && state.sessionId != null,
                    decoration: InputDecoration(
                      hintText: isLoading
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
                    onSubmitted: (_) => _sendMessage(context),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: isLoading || state.sessionId == null
                      ? null
                      : () => _sendMessage(context),
                  icon: const Icon(Icons.send),
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: isLoading || state.sessionId == null
                      ? null
                      : () => _toggleRecording(context, state),
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                  color: _isRecording ? Colors.red : Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
