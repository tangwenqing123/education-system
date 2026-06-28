import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScenarioListPage extends StatelessWidget {
  const ScenarioListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scenarios = [
      {'id': 'shopping', 'name': '购物', 'icon': '🛍️', 'level': '入门', 'progress': 0.6},
      {'id': 'restaurant', 'name': '餐厅', 'icon': '🍽️', 'level': '初级', 'progress': 0.3},
      {'id': 'school', 'name': '校园', 'icon': '🏫', 'level': '初级', 'progress': 0.0},
      {'id': 'hospital', 'name': '医院', 'icon': '🏥', 'level': '中级', 'progress': 0.0},
      {'id': 'travel', 'name': '旅行', 'icon': '✈️', 'level': '中级', 'progress': 0.0},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AI情景口语')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: scenarios.map((s) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Text(s['icon'] as String, style: const TextStyle(fontSize: 36)),
            title: Text(s['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('难度：${s['level']}', style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: s['progress'] as double,
                  backgroundColor: Colors.grey[200],
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/scenario/${s['id']}'),
          ),
        )).toList(),
      ),
    );
  }
}
