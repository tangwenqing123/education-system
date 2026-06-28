import 'package:flutter/material.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  String _period = 'day';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('学习报告')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 时段切换
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: ['day', 'week', 'month'].map((p) => Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _period = p),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _period == p ? Colors.blue : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      {'day': '今日', 'week': '本周', 'month': '本月'}[p]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _period == p ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // 概览卡片
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOverview(Icons.timer, '学习时长', '45分钟'),
                  _buildOverview(Icons.task_alt, '完成任务', '3/5'),
                  _buildOverview(Icons.local_fire_department, '连续打卡', '5天'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 模块用时分布
          const Text('学习分布', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildModuleBar('课本学习', 0.4, Colors.blue),
                  _buildModuleBar('跟读纠音', 0.25, Colors.green),
                  _buildModuleBar('单词学习', 0.2, Colors.orange),
                  _buildModuleBar('听力训练', 0.15, Colors.purple),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 口语得分趋势
          const Text('口语得分趋势', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 160,
                child: Center(
                  child: Text('折线图区域\n(本周口语得分趋势)', textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[400])),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildModuleBar(String name, double ratio, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(name, style: const TextStyle(fontSize: 13))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: Colors.grey[200],
                color: color,
                minHeight: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('${(ratio * 100).toInt()}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
