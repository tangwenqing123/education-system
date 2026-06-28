import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 个人信息
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(radius: 36, backgroundColor: Colors.blue[100],
                    child: const Icon(Icons.person, size: 40, color: Colors.blue)),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('小明同学', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('三年级 · 阳光小学', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 学习数据
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('15', '学习天数'),
                  _buildStatItem('28h', '学习时长'),
                  _buildStatItem('5', '勋章'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 功能入口
          _buildMenuItem(Icons.calendar_month, '打卡日历', () {}),
          _buildMenuItem(Icons.assessment, '学习报告', () => context.push('/report')),
          _buildMenuItem(Icons.book, '生词本', () {}),
          _buildMenuItem(Icons.error_outline, '错题本', () => context.push('/assessment/errors')),
          _buildMenuItem(Icons.diamond_outlined, '会员中心', () {}),
          _buildMenuItem(Icons.settings_outlined, '设置', () => context.push('/settings')),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
