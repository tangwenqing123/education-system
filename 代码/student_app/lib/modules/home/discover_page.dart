import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _tabs = ['推荐', '热门', '考级', '儿歌', '故事'];
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('发现')),
      body: Column(
        children: [
          // Tab 栏
          Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _tabs.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_tabs[i]),
                  selected: _currentTab == i,
                  onSelected: (_) => setState(() => _currentTab = i),
                ),
              ),
            ),
          ),
          Expanded(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_currentTab) {
      case 0: return _buildRecommendTab();
      case 1: return _buildHotTab();
      case 2: return _buildExamTab();
      default: return _buildStoryTab();
    }
  }

  Widget _buildRecommendTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionCard('今日推荐', '根据你的学习情况，推荐复习 Unit 3', Icons.auto_awesome, Colors.purple, () {}),
        _buildSectionCard('薄弱音素', '你的 /θ/ /ð/ 发音需要加强', Icons.mic, Colors.orange, () => context.push('/pronunciation/1')),
        _buildSectionCard('热门课程', '1000+ 同学正在学习', Icons.trending_up, Colors.red, () {}),
      ],
    );
  }

  Widget _buildHotTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, i) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: Colors.primaries[i % Colors.primaries.length].withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text('${i + 1}', style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.primaries[i % Colors.primaries.length],
              fontSize: 18,
            ))),
          ),
          title: Text('热门课程 ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${(1000 - i * 100)}人学习', style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }

  Widget _buildExamTab() {
    final exams = ['KET 词汇', 'PET 词汇', '自然拼读', '国际音标'];
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.2,
      ),
      itemCount: exams.length,
      itemBuilder: (_, i) => Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon([Icons.school, Icons.auto_stories, Icons.abc, Icons.music_note][i], size: 40, color: Colors.blue),
            const SizedBox(height: 12),
            Text(exams[i], style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, i) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Container(
              width: 100, height: 80,
              decoration: BoxDecoration(
                color: Colors.primaries[i].withOpacity(0.2),
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              ),
              child: Center(child: Text(['🎵', '📖', '🎨', '🎪'][i], style: const TextStyle(fontSize: 32))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(['英文儿歌', '小故事', '趣味绘本', '童话剧场'][i],
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('适合 ${["入门", "基础", "进阶", "中级"][i]} 水平',
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
