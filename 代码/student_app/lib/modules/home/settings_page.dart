import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGroup('账号安全', [
            _buildItem('手机号', '138****8888'),
            _buildItem('修改密码', ''),
            _buildItem('微信绑定', '已绑定'),
          ]),
          const SizedBox(height: 16),
          _buildGroup('通用', [
            _buildItem('清除缓存', '128MB'),
            _buildItem('字体大小', '标准'),
            _buildItem('播放设置', '仅WiFi'),
          ]),
          const SizedBox(height: 16),
          _buildGroup('关于', [
            _buildItem('版本号', 'v1.0.0'),
            _buildItem('用户协议', ''),
            _buildItem('隐私政策', ''),
          ]),
        ],
      ),
    );
  }

  Widget _buildGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ),
        Card(
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildItem(String title, String subtitle) {
    return ListTile(
      title: Text(title),
      trailing: subtitle.isNotEmpty
          ? Text(subtitle, style: const TextStyle(color: Colors.grey))
          : const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}
