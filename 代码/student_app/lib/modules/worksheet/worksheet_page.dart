import 'package:flutter/material.dart';

class WorksheetPage extends StatelessWidget {
  const WorksheetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('纸质学案')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.document_scanner, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('拍照扫描学案', style: TextStyle(fontSize: 18, color: Colors.grey)),
            SizedBox(height: 8),
            Text('扫码或拍照提交纸质学案', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
