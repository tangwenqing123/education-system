import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/textbook_player.dart';

class LessonDetailPage extends StatefulWidget {
  final String lessonId;
  const LessonDetailPage({super.key, required this.lessonId});

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  bool _showChinese = true;
  bool _showEnglish = true;
  int _currentSentence = 0;
  double _playbackSpeed = 1.0;
  bool _isPlaying = false;

  // 模拟数据
  final _sentences = List.generate(8, (i) => {
    'en': 'This is sentence ${i + 1} of the lesson.',
    'zh': '这是课文的第 ${i + 1} 个句子。',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${widget.lessonId.replaceAll('lesson_', '')}'),
        actions: [
          // 隐藏中文
          IconButton(
            icon: Icon(_showChinese ? Icons.text_fields : Icons.text_fields_outlined,
                color: _showChinese ? Colors.blue : Colors.grey),
            tooltip: '显示/隐藏中文',
            onPressed: () => setState(() => _showChinese = !_showChinese),
          ),
          // 隐藏英文
          IconButton(
            icon: Icon(_showEnglish ? Icons.abc : Icons.abc_outlined,
                color: _showEnglish ? Colors.blue : Colors.grey),
            tooltip: '显示/隐藏英文',
            onPressed: () => setState(() => _showEnglish = !_showEnglish),
          ),
          // 倍速
          PopupMenuButton<double>(
            icon: Text('${_playbackSpeed}x',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            onSelected: (s) => setState(() => _playbackSpeed = s),
            itemBuilder: (_) => [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0]
                .map((s) => PopupMenuItem(
                  value: s,
                  child: Text('${s}x ${s == _playbackSpeed ? "✓" : ""}'),
                ))
                .toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 音频播放器组件
          TextbookPlayer(
            sentences: _sentences,
            audioUrl: 'https://audio.example.com/lesson.mp3',
          ),
          const Divider(height: 1),

          // 句子列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sentences.length,
              itemBuilder: (_, i) => _buildSentenceCard(i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: _currentSentence > 0
                    ? () => setState(() => _currentSentence--)
                    : null,
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  color: Colors.white,
                  onPressed: () => setState(() => _isPlaying = !_isPlaying),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: _currentSentence < _sentences.length - 1
                    ? () => setState(() => _currentSentence++)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('第 ${_currentSentence + 1}/${_sentences.length} 句',
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildSentenceCard(int index) {
    final sentence = _sentences[index];
    final isCurrent = index == _currentSentence;

    return GestureDetector(
      onTap: () => setState(() => _currentSentence = index),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isCurrent ? Colors.blue : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_showEnglish)
                Text(sentence['en'] as String,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent ? Colors.blue : Colors.black87,
                    )),
              if (_showEnglish && _showChinese) const SizedBox(height: 8),
              if (_showChinese)
                Text(sentence['zh'] as String,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
