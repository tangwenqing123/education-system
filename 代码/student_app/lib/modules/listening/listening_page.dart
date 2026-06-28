import 'package:flutter/material.dart';

class ListeningPage extends StatefulWidget {
  const ListeningPage({super.key});

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {
  String _selectedLevel = '全部';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('听力训练')),
      body: Column(
        children: [
          // 难度筛选
          Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 5,
              itemBuilder: (_, i) {
                final levels = ['全部', '入门', '基础', '进阶', '高阶'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(levels[i]),
                    selected: _selectedLevel == levels[i],
                    onSelected: (_) => setState(() => _selectedLevel = levels[i]),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 8,
              itemBuilder: (_, i) {
                final types = ['🎵', '📖', '📝'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Text(types[i % 3], style: const TextStyle(fontSize: 32)),
                    title: Text('听力材料 ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(['儿歌', '小故事', '短文理解'][i % 3], style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.headphones, size: 20, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text('${3 + i}m', style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
