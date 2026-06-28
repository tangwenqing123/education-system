import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'modules/home/login_page.dart';
import 'modules/home/home_page.dart';
import 'modules/textbook/textbook_page.dart';
import 'modules/textbook/lesson_detail_page.dart';
import 'modules/pronunciation/pronunciation_page.dart';
import 'modules/pronunciation/sentence_evaluation_page.dart';
import 'modules/scenario/scenario_list_page.dart';
import 'modules/scenario/dialog_page.dart';
import 'modules/vocabulary/vocabulary_page.dart';
import 'modules/listening/listening_page.dart';
import 'modules/report/report_page.dart';
import 'modules/assessment/assessment_page.dart';
import 'modules/assessment/error_book_page.dart';
import 'modules/worksheet/worksheet_page.dart';
import 'modules/home/profile_page.dart';
import 'modules/home/settings_page.dart';

class StudentApp extends ConsumerWidget {
  const StudentApp({super.key});

  static final _router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
      GoRoute(path: '/textbook', builder: (_, __) => const TextbookPage()),
      GoRoute(path: '/textbook/:lessonId', builder: (_, state) => LessonDetailPage(lessonId: state.pathParameters['lessonId']!)),
      GoRoute(path: '/pronunciation/:lessonId', builder: (_, state) => PronunciationPage(lessonId: state.pathParameters['lessonId']!)),
      GoRoute(path: '/pronunciation/:lessonId/:sentenceId', builder: (_, state) => SentenceEvaluationPage(
        lessonId: state.pathParameters['lessonId']!,
        sentenceId: state.pathParameters['sentenceId']!,
      )),
      GoRoute(path: '/scenario', builder: (_, __) => const ScenarioListPage()),
      GoRoute(path: '/scenario/:sceneId', builder: (_, state) => DialogPage(sceneId: state.pathParameters['sceneId']!)),
      GoRoute(path: '/vocabulary', builder: (_, __) => const VocabularyPage()),
      GoRoute(path: '/listening', builder: (_, __) => const ListeningPage()),
      GoRoute(path: '/report', builder: (_, __) => const ReportPage()),
      GoRoute(path: '/assessment', builder: (_, __) => const AssessmentPage()),
      GoRoute(path: '/assessment/errors', builder: (_, __) => const ErrorBookPage()),
      GoRoute(path: '/worksheet', builder: (_, __) => const WorksheetPage()),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '智能英语学习系统',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
