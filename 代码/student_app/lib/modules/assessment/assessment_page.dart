import 'package:flutter/material.dart';

class AssessmentPage extends StatelessWidget {
  const AssessmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('作业与测评')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('待完成', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(3, (i) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.assignment, color: Colors.orange),
              ),
              title: Text('Unit ${i + 1} 单元练习'),
              subtitle: Text('截止日期: 2026-06-2${i + 0}'),
              trailing: const Icon(Icons.chevron_right),
            ),
          )),

          const SizedBox(height: 24),
          const Text('已完成', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(2, (i) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check_circle, color: Colors.green),
              ),
              title: Text('Unit ${i + 4} 单元练习'),
              subtitle: const Text('得分: 92分'),
              trailing: const Icon(Icons.chevron_right),
            ),
          )),
        ],
      ),
    );
  }
}
