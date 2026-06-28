import 'package:flutter/material.dart';

/// 共享 UI 组件

// ====== 评分雷达图 ======
class ScoreRadarChart extends StatelessWidget {
  final int accuracy;
  final int fluency;
  final int completeness;
  final int intonation;

  const ScoreRadarChart({
    super.key,
    required this.accuracy,
    required this.fluency,
    required this.completeness,
    required this.intonation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: Text('四维雷达图', style: TextStyle(color: Colors.grey))),
    );
  }
}

// ====== 评分卡片 ======
class ScoreCard extends StatelessWidget {
  final int score;
  final String label;

  const ScoreCard({super.key, required this.score, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: score / 100,
                strokeWidth: 6,
                backgroundColor: Colors.grey[200],
                color: _scoreColor(score),
              ),
              Text('$score', style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _scoreColor(score),
              )),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Color _scoreColor(int s) {
    if (s >= 85) return Colors.green;
    if (s >= 70) return Colors.orange;
    return Colors.red;
  }
}

// ====== 波形可视化 ======
class WaveformVisualizer extends StatelessWidget {
  final List<double> amplitudes;

  const WaveformVisualizer({super.key, required this.amplitudes});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text('波形可视化区域', style: TextStyle(color: Colors.grey[400])),
      ),
    );
  }
}

// ====== 年级选择器 ======
class GradeSelector extends StatelessWidget {
  final String? selectedGradeId;
  final ValueChanged<String> onChanged;

  const GradeSelector({super.key, this.selectedGradeId, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedGradeId,
          isExpanded: true,
          hint: const Text('选择年级'),
          items: ['三年级', '四年级', '五年级', '六年级', '七年级', '八年级', '九年级']
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ====== 学习任务卡片 ======
class TaskCard extends StatelessWidget {
  final String title;
  final String type;
  final bool completed;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.title, required this.type, required this.completed, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          completed ? Icons.check_circle : Icons.radio_button_unchecked,
          color: completed ? Colors.green : Colors.grey,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(_typeLabel(type), style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'textbook': return '课本学习';
      case 'pronunciation': return '跟读纠音';
      case 'vocabulary': return '单词学习';
      case 'listening': return '听力训练';
      default: return type;
    }
  }
}

// ====== 底部导航栏 ======
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: '首页'),
        BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), activeIcon: Icon(Icons.menu_book), label: '学习'),
        BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: '发现'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: '我的'),
      ],
    );
  }
}
