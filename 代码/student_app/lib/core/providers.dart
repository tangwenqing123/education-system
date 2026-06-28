import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ai/ai_engine.dart';
import 'ai/mock_ai_engine.dart';
import 'audio/audio_service.dart';
import 'auth/auth_service.dart';
import 'network/network_service.dart';
import 'storage/storage_service.dart';

// ====== 服务提供者 ======

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final networkServiceProvider = Provider<NetworkService>((ref) {
  return NetworkService(auth: ref.read(authServiceProvider));
});

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final audioServiceProvider = Provider<AudioService>((ref) => AudioService());

// ====== AI 引擎提供者 ======
// 开发阶段使用 MockAiEngine，生产环境替换为你的真实引擎
final aiEngineProvider = Provider<IAiEngine>((ref) => MockAiEngine());

// ====== 数据提供者（模拟数据） ======

// 今日任务
final todayTasksProvider = Provider<List<Map<String, dynamic>>>((ref) => [
  {'id': 't1', 'title': 'Unit 3 课文跟读', 'type': 'textbook', 'target_id': 'l1', 'completed': true, 'subtitle': 'Lesson 1 Hello!'},
  {'id': 't2', 'title': '单词听写 Unit 3', 'type': 'vocabulary', 'target_id': 'u3', 'completed': false, 'subtitle': '15个单词'},
  {'id': 't3', 'title': '情景对话：购物', 'type': 'pronunciation', 'target_id': 'shopping', 'completed': false, 'subtitle': 'AI 口语练习'},
]);

// 课本列表
final textbookListProvider = Provider<List<Map<String, dynamic>>>((ref) => [
  {'id': 'pep_3a', 'name': '人教PEP 三年级上册', 'version': 'pep', 'grade': '三年级'},
  {'id': 'pep_3b', 'name': '人教PEP 三年级下册', 'version': 'pep', 'grade': '三年级'},
  {'id': 'pep_7a', 'name': '人教PEP 七年级上册', 'version': 'pep', 'grade': '七年级'},
]);

// 学习报告
final dailyReportProvider = Provider<Map<String, dynamic>>((ref) => {
  'total_minutes': 45,
  'complete_tasks': 3,
  'total_tasks': 5,
  'check_in_days': 5,
  'module_minutes': {'textbook': 20, 'pronunciation': 12, 'vocabulary': 8, 'listening': 5},
});
