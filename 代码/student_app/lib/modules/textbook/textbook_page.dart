import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TextbookPage extends StatefulWidget {
  const TextbookPage({super.key});

  @override
  State<TextbookPage> createState() => _TextbookPageState();
}

class _TextbookPageState extends State<TextbookPage> {
  String _selectedUnit = '全部';

  final _units = ['全部', 'Unit 1', 'Unit 2', 'Unit 3', 'Unit 4', 'Unit 5', 'Unit 6'];
  final _lessons = List.generate(12, (i) => {
    'id': 'lesson_$i',
    'title': 'Lesson ${i + 1}',
    'page': i + 2,
    'unit': 'Unit ${(i ~/ 2) + 1}',
    'progress': i < 5 ? 1.0 : (i < 8 ? 0.5 : 0.0),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('同步课本')),
      body: Column(
        children: [
          // 教材信息
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: const Column(
              children: [
                Text('人教 PEP 三年级上册', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('6个单元 · 12篇课文', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          // 单元筛选
          Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _units.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_units[i]),
                  selected: _selectedUnit == _units[i],
                  onSelected: (_) => setState(() => _selectedUnit = _units[i]),
                ),
              ),
            ),
          ),

          // 课文列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _lessons.length,
              itemBuilder: (_, i) {
                final lesson = _lessons[i];
                if (_selectedUnit != '全部' && lesson['unit'] != _selectedUnit) {
                  return const SizedBox.shrink();
                }
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (lesson['progress'] as double) >= 1.0
                            ? Colors.green[50]
                            : Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        (lesson['progress'] as double) >= 1.0
                            ? Icons.check_circle
                            : Icons.menu_book,
                        color: (lesson['progress'] as double) >= 1.0
                            ? Colors.green
                            : Colors.blue,
                      ),
                    ),
                    title: Text(lesson['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('第${lesson['page']}页 · ${lesson['unit']}',
                        style: const TextStyle(fontSize: 12)),
                    trailing: _buildProgress((lesson['progress'] as double)),
                    onTap: () => context.push('/textbook/${lesson['id']}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(double progress) {
    if (progress >= 1.0) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    if (progress > 0) {
      return SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              backgroundColor: Colors.grey[200],
            ),
            Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }
    return const Icon(Icons.lock_outline, color: Colors.grey);
  }
}
