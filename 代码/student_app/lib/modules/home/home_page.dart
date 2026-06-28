import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../../shared/widgets.dart';
import '../../core/ai/ai_engine.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(todayTasksProvider);
    final report = ref.watch(dailyReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('智能英语学习'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserHeader(report),
            const SizedBox(height: 20),
            const _GradeSelector(),
            const SizedBox(height: 20),
            _buildSectionTitle('今日学习任务', '查看全部'),
            ...tasks.map((t) => TaskCard(
              title: t['title'] as String,
              type: t['type'] as String,
              completed: t['completed'] as bool,
              onTap: () => _navigateToTask(context, t['type'] as String, t['target_id'] as String?),
            )),
            const SizedBox(height: 20),
            _buildSectionTitle('快捷入口', ''),
            const SizedBox(height: 12),
            _QuickEntries(),
            const SizedBox(height: 20),
            _buildCheckInCard(report),
            const SizedBox(height: 20),
            _buildSectionTitle('AI 推荐', '更多'),
            const SizedBox(height: 8),
            _RecommendationsWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(Map<String, dynamic> report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.blue[100],
              child: const Icon(Icons.person, size: 32, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('小明同学', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('三年级 · 已学习 ${report['check_in_days']} 天',
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                  const SizedBox(width: 4),
                  Text('🔥 ${report['check_in_days']}天',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        if (action.isNotEmpty)
          TextButton(onPressed: () {}, child: Text(action, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  Widget _buildCheckInCard(Map<String, dynamic> report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.check_circle_outline, color: Colors.blue, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('今日学习打卡', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('已学习 ${report['total_minutes']} 分钟 · 完成 ${report['complete_tasks']}/${report['total_tasks']} 项任务',
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text('打卡'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToTask(BuildContext context, String type, String? targetId) {
    switch (type) {
      case 'textbook': context.push('/textbook'); break;
      case 'pronunciation': context.push('/pronunciation/${targetId ?? "1"}'); break;
      case 'vocabulary': context.push('/vocabulary'); break;
      case 'listening': context.push('/listening'); break;
    }
  }
}

class _GradeSelector extends StatelessWidget {
  const _GradeSelector();

  @override
  Widget build(BuildContext context) {
    return GradeSelector(
      selectedGradeId: '三年级',
      onChanged: (v) {},
    );
  }
}

class _QuickEntries extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final entries = [
      {'icon': Icons.menu_book, 'label': '同步课本', 'color': Colors.blue, 'route': '/textbook'},
      {'icon': Icons.record_voice_over, 'label': 'AI跟读', 'color': Colors.green, 'route': '/pronunciation/1'},
      {'icon': Icons.chat, 'label': 'AI口语', 'color': Colors.purple, 'route': '/scenario'},
      {'icon': Icons.spellcheck, 'label': '单词', 'color': Colors.orange, 'route': '/vocabulary'},
      {'icon': Icons.headphones, 'label': '听力', 'color': Colors.teal, 'route': '/listening'},
      {'icon': Icons.assessment, 'label': '报告', 'color': Colors.red, 'route': '/report'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1,
      ),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        return GestureDetector(
          onTap: () => context.push(e['route'] as String),
          child: Card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (e['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(e['icon'] as IconData, color: e['color'] as Color, size: 28),
                ),
                const SizedBox(height: 8),
                Text(e['label'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RecommendationsWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final future = ref.read(aiEngineProvider).recommend(
      userId: 'user_001',
      studyDays: 5,
      weakPoints: ['/θ/', '/ð/'],
    );

    return FutureBuilder<List<Recommendation>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final recs = snapshot.data!;
        return SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: recs.length,
            itemBuilder: (_, i) {
              final r = recs[i];
              final colors = [Colors.blue, Colors.green, Colors.orange];
              final icons = [Icons.refresh, Icons.mic, Icons.menu_book];
              return Container(
                width: 220,
                margin: const EdgeInsets.only(right: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icons[i], color: colors[i], size: 20),
                            const SizedBox(width: 8),
                            Text(['复习', '练习', '新课'][i],
                                style: TextStyle(color: colors[i], fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(r.reason, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
