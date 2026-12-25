import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../models/channel.dart';
import '../services/stream_resolver.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.channel});

  final Channel channel;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  static const _maxAutoRetries = 3;

  VideoPlayerController? _controller;
  String? _error;
  bool _loading = true;
  bool _showOverlay = true;
  int _retries = 0;
  Timer? _overlayTimer;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _start();
    _pokeOverlay();
  }

  Future<void> _start() async {
    final old = _controller;
    _controller = null;
    old?.removeListener(_onTick);
    await old?.dispose();
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Se resuelve siempre de nuevo: la URL de Dailymotion lleva token.
      final url = await resolveStreamUrl(widget.channel);
      final c = VideoPlayerController.networkUrl(
        Uri.parse(url),
        formatHint: VideoFormat.hls,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      c.addListener(_onTick);
      await c.play();
      setState(() {
        _controller = c;
        _loading = false;
      });
    } catch (e) {
      _fail(e.toString());
    }
  }

  void _onTick() {
    final c = _controller;
    if (c != null && c.value.hasError) {
      _fail(c.value.errorDescription ?? 'Error de reproducción');
    }
  }

  void _fail(String msg) {
    if (!mounted) return;
    if (_retries < _maxAutoRetries) {
      _retries++;
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(seconds: 3), _start);
      setState(() {
        _loading = true;
        _error = 'Reconectando ($_retries/$_maxAutoRetries)…';
      });
    } else {
      setState(() {
        _loading = false;
        _error = msg;
      });
    }
  }

  void _manualRetry() {
    _retries = 0;
    _start();
  }

  void _pokeOverlay() {
    _overlayTimer?.cancel();
    setState(() => _showOverlay = true);
    _overlayTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showOverlay = false);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.mediaPlayPause) {
      if (_error != null && !_loading) {
        _manualRetry();
      } else {
        final c = _controller;
        if (c != null) {
          c.value.isPlaying ? c.pause() : c.play();
        }
      }
      _pokeOverlay();
      return KeyEventResult.handled;
    }
    _pokeOverlay();
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _overlayTimer?.cancel();
    _retryTimer?.cancel();
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (c != null && c.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: c.value.aspectRatio,
                  child: VideoPlayer(c),
                ),
              ),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20)),
                    if (!_loading) ...[
                      const SizedBox(height: 12),
                      const Text('Presiona OK para reintentar',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ],
                ),
              ),
            AnimatedOpacity(
              opacity: _showOverlay ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  margin: const EdgeInsets.all(32),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.channel.name,
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
