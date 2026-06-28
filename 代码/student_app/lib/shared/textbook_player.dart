import 'package:flutter/material.dart';
import '../../core/audio/audio_service.dart';

/// 课本音频播放器组件
class TextbookPlayer extends StatefulWidget {
  final List<Map<String, dynamic>> sentences;
  final String? audioUrl;

  const TextbookPlayer({super.key, required this.sentences, this.audioUrl});

  @override
  State<TextbookPlayer> createState() => _TextbookPlayerState();
}

class _TextbookPlayerState extends State<TextbookPlayer> {
  final _audioService = AudioService();
  bool _isPlaying = false;
  double _speed = 1.0;
  int _currentIndex = 0;
  PlayMode _mode = PlayMode.sequential;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // 播放控制
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 模式切换
              IconButton(
                icon: Icon(
                  _mode == PlayMode.sequential ? Icons.repeat : 
                  _mode == PlayMode.loop ? Icons.repeat_one : Icons.shuffle,
                  size: 20,
                ),
                color: _mode != PlayMode.sequential ? Colors.blue : Colors.grey,
                onPressed: () {
                  setState(() {
                    _mode = PlayMode.values[(_mode.index + 1) % PlayMode.values.length];
                  });
                },
              ),

              // 上一句
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: _currentIndex > 0
                    ? () => setState(() => _currentIndex--)
                    : null,
              ),

              // 播放/暂停
              Container(
                decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                child: IconButton(
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  color: Colors.white,
                  onPressed: _togglePlay,
                ),
              ),

              // 下一句
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: _currentIndex < widget.sentences.length - 1
                    ? () => setState(() => _currentIndex++)
                    : null,
              ),

              // 复读模式
              IconButton(
                icon: const Icon(Icons.replay_circle_filled, size: 20),
                color: _mode == PlayMode.repeat ? Colors.blue : Colors.grey,
                onPressed: () {
                  setState(() {
                    _mode = _mode == PlayMode.repeat ? PlayMode.sequential : PlayMode.repeat;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 进度 + 倍速
          Row(
            children: [
              Text('${_currentIndex + 1}/${widget.sentences.length}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),

              Expanded(
                child: Slider(
                  value: _currentIndex.toDouble(),
                  min: 0,
                  max: (widget.sentences.length - 1).toDouble(),
                  divisions: widget.sentences.length - 1,
                  onChanged: (v) => setState(() => _currentIndex = v.toInt()),
                ),
              ),

              // 倍速
              PopupMenuButton<double>(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${_speed}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                onSelected: (s) => setState(() => _speed = s),
                itemBuilder: (_) => [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0]
                    .map((s) => PopupMenuItem(value: s, child: Text('${s}x ${s == _speed ? "✓" : ""}')))
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying && _mode == PlayMode.repeat) {
      // 复读模式：播放当前句，停顿时长 = 句子时长 * 1.5
      _playCurrentSentence();
    }
  }

  Future<void> _playCurrentSentence() async {
    // 模拟播放
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted || !_isPlaying) return;

    // 播放结束，继续下一句或停止
    if (_mode == PlayMode.repeat) {
      // 复读模式：留白等待跟读
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return;
      _playCurrentSentence(); // 再播一遍
    } else if (_currentIndex < widget.sentences.length - 1) {
      setState(() => _currentIndex++);
      _playCurrentSentence();
    } else {
      setState(() => _isPlaying = false);
    }
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}

enum PlayMode { sequential, loop, repeat, shuffle }
