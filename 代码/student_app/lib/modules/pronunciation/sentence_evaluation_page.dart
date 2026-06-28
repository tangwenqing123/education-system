import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../../shared/widgets.dart';
import '../../core/ai/ai_engine.dart';

class SentenceEvaluationPage extends ConsumerStatefulWidget {
  final String lessonId;
  final String sentenceId;

  const SentenceEvaluationPage({
    super.key,
    required this.lessonId,
    required this.sentenceId,
  });

  @override
  ConsumerState<SentenceEvaluationPage> createState() => _SentenceEvaluationPageState();
}

class _SentenceEvaluationPageState extends ConsumerState<SentenceEvaluationPage> {
  bool _isRecording = false;
  bool _hasResult = false;
  bool _isPlaying = false;
  PronunciationResult? _result;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('单句测评')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 原文展示
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                child: const Column(
                  children: [
                    Text('This is a sample sentence.',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    SizedBox(height: 8),
                    Text('这是一个示例句子。', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 标准音频
            OutlinedButton.icon(
              onPressed: () => setState(() => _isPlaying = !_isPlaying),
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(_isPlaying ? '暂停' : '听标准发音'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
            ),
            const SizedBox(height: 24),

            // 录音区
            _buildRecordingArea(),
            const SizedBox(height: 24),

            // 结果区（来自 AI 引擎）
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('AI 评测中...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),

            if (_hasResult && _result != null) _buildResultArea(_result!),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingArea() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: _isRecording
                    ? const Icon(Icons.graphic_eq, size: 40, color: Colors.blue)
                    : Text('点击按钮开始录音', style: TextStyle(color: Colors.grey[400])),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onLongPressStart: (_) => setState(() => _isRecording = true),
              onLongPressEnd: (_) => _submitEvaluation(),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red : Colors.blue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isRecording ? Colors.red : Colors.blue).withOpacity(0.3),
                      blurRadius: 12, spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(_isRecording ? Icons.stop : Icons.mic, color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(height: 8),
            Text(_isRecording ? '录音中... 松开停止' : '长按开始录音',
                style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Future<void> _submitEvaluation() async {
    setState(() {
      _isRecording = false;
      _isLoading = true;
    });

    // 调用 AI 引擎进行口语评测
    final ai = ref.read(aiEngineProvider);
    final result = await ai.evaluatePronunciation(
      audioFilePath: '/tmp/recording.wav',
      referenceText: 'This is a sample sentence.',
    );

    setState(() {
      _result = result;
      _hasResult = true;
      _isLoading = false;
    });
  }

  Widget _buildResultArea(PronunciationResult result) {
    return Column(
      children: [
        // 总分
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('总分', style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 8),
                Text('${result.overallScore}',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ScoreCard(score: result.dimensions.accuracy, label: '准确度'),
                    ScoreCard(score: result.dimensions.fluency, label: '流利度'),
                    ScoreCard(score: result.dimensions.completeness, label: '完整度'),
                    ScoreCard(score: result.dimensions.intonation, label: '语调'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 逐词分析
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('逐词分析', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: result.wordResults.map((w) => _buildWordChip(w)).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 优化建议
        Card(
          color: Colors.blue[50],
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(result.overallSuggestion, style: const TextStyle(fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 底部操作
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() { _hasResult = false; _result = null; }),
                icon: const Icon(Icons.refresh),
                label: const Text('再试一次'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.headphones),
                label: const Text('听录音'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.skip_next),
                label: const Text('完成'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWordChip(WordResult w) {
    Color color;
    switch (w.status) {
      case WordStatus.correct: color = Colors.green; break;
      case WordStatus.error: color = Colors.red; break;
      case WordStatus.omission: color = Colors.orange; break;
      case WordStatus.addition: color = Colors.blue; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(w.word, style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 15)),
          if (w.suggestion.isNotEmpty)
            Text(w.suggestion, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }
}
