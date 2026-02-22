import 'package:flutter/material.dart';
import '../../domain/entities/message.dart';

class ReadAlongText extends StatefulWidget {
  final Message message;
  final Stream<Duration> positionStream;
  final TextStyle? style;
  final TextStyle? highlightStyle;
  final TextAlign textAlign;

  const ReadAlongText({
    super.key,
    required this.message,
    required this.positionStream,
    this.style,
    this.highlightStyle,
    this.textAlign = TextAlign.center,
  });

  @override
  State<ReadAlongText> createState() => _ReadAlongTextState();
}

class _ReadAlongTextState extends State<ReadAlongText> {
  final List<GlobalKey> _wordKeys = [];
  int _lastActiveIndex = -1;

  @override
  void initState() {
    super.initState();
    _initializeKeys();
  }

  @override
  void didUpdateWidget(ReadAlongText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAlignment = oldWidget.message.metadata?.alignment;
    final newAlignment = widget.message.metadata?.alignment;
    final alignmentLengthChanged =
        (oldAlignment?.words.length ?? 0) != (newAlignment?.words.length ?? 0);
    if (widget.message.id != oldWidget.message.id || alignmentLengthChanged) {
      _initializeKeys();
      _lastActiveIndex = -1;
    }
  }

  void _initializeKeys() {
    final alignment = widget.message.metadata?.alignment;
    if (alignment != null) {
      _wordKeys.clear();
      for (int i = 0; i < alignment.words.length; i++) {
        _wordKeys.add(GlobalKey());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final alignment = widget.message.metadata?.alignment;

    // Fallback to static text if no alignment data
    if (alignment == null || alignment.words.isEmpty) {
      return Text(
        widget.message.content,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }
    if (_wordKeys.length != alignment.words.length) {
      _initializeKeys();
      _lastActiveIndex = -1;
    }

    return StreamBuilder<Duration>(
      stream: widget.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final currentMs = position.inMilliseconds;

        // Find the index of the word currently being spoken
        int activeIndex = -1;
        for (int i = 0; i < alignment.startTimesMs.length; i++) {
          if (currentMs >= alignment.startTimesMs[i] &&
              currentMs <= alignment.endTimesMs[i]) {
            activeIndex = i;
            break;
          }
        }

        // Auto-scroll when active word changes
        if (activeIndex != -1 && activeIndex != _lastActiveIndex) {
          _lastActiveIndex = activeIndex;
          // Capture current keys length to avoid race with re-init
          final keysSnapshot = List<GlobalKey>.of(_wordKeys);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (activeIndex >= 0 && activeIndex < keysSnapshot.length) {
              final ctx = keysSnapshot[activeIndex].currentContext;
              if (ctx != null) {
                Scrollable.ensureVisible(
                  ctx,
                  duration: const Duration(milliseconds: 300),
                  alignment: 0.5,
                  curve: Curves.easeInOut,
                );
              }
            }
          });
        }

        final wordCount = alignment.words.length;
        return Wrap(
          alignment: _getWrapAlignment(widget.textAlign),
          children: List.generate(wordCount, (index) {
            final isLast = index == wordCount - 1;
            final isActive = index == activeIndex;

            return Padding(
              key: index < _wordKeys.length ? _wordKeys[index] : null,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                alignment.words[index] + (isLast ? "" : ""),
                style: isActive
                    ? (widget.highlightStyle ??
                        widget.style?.copyWith(
                            color: Colors.yellow, fontWeight: FontWeight.bold))
                    : widget.style,
              ),
            );
          }),
        );
      },
    );
  }

  WrapAlignment _getWrapAlignment(TextAlign textAlign) {
    switch (textAlign) {
      case TextAlign.left:
      case TextAlign.start:
        return WrapAlignment.start;
      case TextAlign.right:
      case TextAlign.end:
        return WrapAlignment.end;
      case TextAlign.center:
        return WrapAlignment.center;
      case TextAlign.justify:
        return WrapAlignment.start;
    }
  }
}
