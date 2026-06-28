import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VocabularyPage extends StatefulWidget {
  const VocabularyPage({super.key});

  @override
  State<VocabularyPage> createState() => _VocabularyPageState();
}

class _VocabularyPageState extends State<VocabularyPage> {
  final _tabs = ['课本单词', '生词本', '闯关'];
  int _currentTab = 0;

  final _words = List.generate(15, (i) => {
    'word': _wordsList[i],
    'phonetic': '/wɜːrd ${i + 1}/',
    'meaning': _meanings[i],
    'mastered': i < 6,
  });

  static const _wordsList = ['apple', 'banana', 'cat', 'dog', 'elephant',
    'fish', 'girl', 'house', 'ice', 'juice',
    'kite', 'lion', 'monkey', 'nose', 'orange'];

  static const _meanings = ['苹果', '香蕉', '猫', '狗', '大象',
    '鱼', '女孩', '房子', '冰', '果汁',
    '风筝', '狮子', '猴子', '鼻子', '橙子'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('单词学习')),
      body: Column(
        children: [
          // Tab 切换
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: List.generate(_tabs.length, (i) => Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentTab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _currentTab == i ? Colors.blue : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _tabs[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _currentTab == i ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              )),
            ),
          ),

          // 单词列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _words.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _currentTab == 0 ? 'Unit 3 关联单词' : '我的生词',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  );
                }
                return _buildWordCard(_words[i - 1]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordCard(Map<String, dynamic> word) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: (word['mastered'] as bool) ? Colors.green[50] : Colors.orange[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.spellcheck,
            color: (word['mastered'] as bool) ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(word['word'] as String,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        subtitle: Text('${word['phonetic']}  ${word['meaning']}',
            style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (word['mastered'] as bool)
              const Icon(Icons.check_circle, color: Colors.green, size: 20)
            else
              const Icon(Icons.timelapse, color: Colors.orange, size: 20),
            const SizedBox(width: 4),
            const Icon(Icons.volume_up, size: 20, color: Colors.blue),
          ],
        ),
        onTap: () => _showWordDetail(word),
      ),
    );
  }

  void _showWordDetail(Map<String, dynamic> word) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(word['word'] as String,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.volume_up, size: 28),
                  onPressed: () {},
                ),
              ],
            ),
            Text(word['phonetic'] as String,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 12),
            Text(word['meaning'] as String,
                style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            const Text('例句：', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('I have an apple.'),
            const Text('我有一个苹果。', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.mic),
                    label: const Text('跟读打分'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.bookmark_add),
                    label: const Text('加入生词本'),
                  ),
                ),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }
}
