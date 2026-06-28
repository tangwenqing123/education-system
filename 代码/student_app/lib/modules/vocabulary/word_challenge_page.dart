import 'package:flutter/material.dart';

class WordChallengePage extends StatefulWidget {
  const WordChallengePage({super.key});

  @override
  State<WordChallengePage> createState() => _WordChallengePageState();
}

class _WordChallengePageState extends State<WordChallengePage> {
  int _currentLevel = 1;
  int _score = 0;
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;

  final _questions = [
    {'word': 'apple', 'meaning': '苹果', 'options': ['苹果', '香蕉', '橘子', '葡萄']},
    {'word': 'banana', 'meaning': '香蕉', 'options': ['苹果', '香蕉', '橘子', '葡萄']},
    {'word': 'cat', 'meaning': '猫', 'options': ['狗', '猫', '鸟', '鱼']},
    {'word': 'dog', 'meaning': '狗', 'options': ['狗', '猫', '鸟', '鱼']},
    {'word': 'elephant', 'meaning': '大象', 'options': ['老虎', '狮子', '大象', '长颈鹿']},
  ];

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _questions.length) {
      return _buildResultPage();
    }

    final q = _questions[_currentIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text('闯关 - 第 $_currentLevel 关'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('$currentLevel/${_questions.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 关卡进度条
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 40),

            // 单词
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 36, color: Colors.blue),
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  Text(q['word'] as String,
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('请选择正确的中文意思',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 选项
            ...((q['options'] as List<String>).map((opt) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: _showResult ? null : () => _selectAnswer(opt),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  side: BorderSide(
                    color: _selectedAnswer == opt
                        ? (opt == q['meaning'] ? Colors.green : Colors.red)
                        : Colors.grey[300]!,
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  backgroundColor: _selectedAnswer == opt
                      ? (opt == q['meaning'] ? Colors.green.withOpacity(0.05) : Colors.red.withOpacity(0.05))
                      : null,
                ),
                child: Text(opt, style: const TextStyle(fontSize: 18, color: Colors.black87)),
              ),
            ))),
          ],
        ),
      ),
    );
  }

  void _selectAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
      if (answer == _questions[_currentIndex]['meaning']) {
        _score += 20;
      }
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _currentIndex++;
        _currentLevel++;
        _selectedAnswer = null;
        _showResult = false;
      });
    });
  }

  Widget _buildResultPage() {
    return Scaffold(
      appBar: AppBar(title: const Text('闯关完成')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
              const SizedBox(height: 24),
              const Text('太棒了！', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('得分: $_score / 100',
                  style: const TextStyle(fontSize: 22, color: Colors.blue, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('正确率: ${(_score / 20).toInt()}/${_questions.length}',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _currentIndex = 0;
                    _currentLevel = 1;
                    _score = 0;
                  });
                },
                child: const Text('再玩一次'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
