import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PronunciationPage extends StatelessWidget {
  final String lessonId;
  const PronunciationPage({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('跟读测评 - Lesson $lessonId')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 关卡进度
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('关卡进度', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: i < 3 ? Colors.green : (i == 3 ? Colors.blue : Colors.grey[200]),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        i < 3 ? Icons.check : (i == 3 ? Icons.mic : Icons.lock),
                        color: Colors.white, size: 18,
                      ),
                    )),
                  ),
                  const SizedBox(height: 8),
                  const Text('3/6 已完成', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 操作按钮
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons. playlist_play),
                  label: const Text('整课测评'),
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.shuffle),
                  label: const Text('随机抽查'),
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 句子列表
          const Text('句子列表', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(8, (i) => _buildSentenceItem(context, i)),
        ],
      ),
    );
  }

  Widget _buildSentenceItem(BuildContext context, int index) {
    final statuses = ['done', 'done', 'done', 'active', 'locked', 'locked', 'locked', 'locked'];
    final status = statuses[index];

    IconData icon;
    Color color;
    switch (status) {
      case 'done': icon = Icons.check_circle; color = Colors.green; break;
      case 'active': icon = Icons.mic; color = Colors.blue; break;
      default: icon = Icons.lock; color = Colors.grey; break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color, size: 28),
        title: Text('This is sentence ${index + 1}.'),
        subtitle: Text('这是第 ${index + 1} 个句子', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: status == 'active'
            ? const Icon(Icons.chevron_right)
            : (status == 'done' ? const Text('92分', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)) : null),
        onTap: status != 'locked'
            ? () => context.push('/pronunciation/$lessonId/sentence_$index')
            : null,
      ),
    );
  }
}
