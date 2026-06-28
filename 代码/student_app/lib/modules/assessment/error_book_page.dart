import 'package:flutter/material.dart';

class ErrorBookPage extends StatelessWidget {
  const ErrorBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('错题本')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Chip(
            label: const Text('共 12 道错题'),
            backgroundColor: Colors.red[50],
          ),
          const SizedBox(height: 12),
          ...List.generate(5, (i) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                ),
              ),
              title: Text('apple 的复数形式是？', style: const TextStyle(fontSize: 15)),
              subtitle: Text('你的答案: apples ✓', style: const TextStyle(color: Colors.orange, fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
            ),
          )),
        ],
      ),
    );
  }
}
