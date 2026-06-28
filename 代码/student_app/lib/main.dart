/// 智能英语学习系统 - 学生端 App
/// MVP 版本: v0.1.0
/// 覆盖: 三年级 + 七年级（人教 PEP 版）

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProviderScope(child: const StudentApp()));
}
