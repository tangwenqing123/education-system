/// 数据模型定义

class UserInfo {
  final String userId;
  final String nickname;
  final String avatarUrl;
  final String? gradeId;
  final String? gradeName;
  final String? schoolName;
  final int totalStudyDays;
  final int totalDurationMinutes;
  final DateTime createdAt;

  UserInfo({
    required this.userId,
    required this.nickname,
    required this.avatarUrl,
    this.gradeId,
    this.gradeName,
    this.schoolName,
    required this.totalStudyDays,
    required this.totalDurationMinutes,
    required this.createdAt,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
    userId: json['user_id'] ?? '',
    nickname: json['nickname'] ?? '',
    avatarUrl: json['avatar_url'] ?? '',
    gradeId: json['grade_id'],
    gradeName: json['grade_name'],
    schoolName: json['school_name'],
    totalStudyDays: json['total_study_days'] ?? 0,
    totalDurationMinutes: json['total_duration_minutes'] ?? 0,
    createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
  );
}

class Grade {
  final String id;
  final String name;
  final List<String> textbookIds;

  Grade({required this.id, required this.name, required this.textbookIds});
}

class Textbook {
  final String id;
  final String name;
  final String version; // pep / 外研版 / 译林版
  final String gradeId;
  final List<Unit> units;

  Textbook({required this.id, required this.name, required this.version, required this.gradeId, required this.units});

  factory Textbook.fromJson(Map<String, dynamic> json) => Textbook(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    version: json['version'] ?? 'pep',
    gradeId: json['grade_id'] ?? '',
    units: (json['units'] as List?)?.map((e) => Unit.fromJson(e)).toList() ?? [],
  );
}

class Unit {
  final String id;
  final String name;
  final int order;
  final List<Lesson> lessons;

  Unit({required this.id, required this.name, required this.order, required this.lessons});

  factory Unit.fromJson(Map<String, dynamic> json) => Unit(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    order: json['order'] ?? 0,
    lessons: (json['lessons'] as List?)?.map((e) => Lesson.fromJson(e)).toList() ?? [],
  );
}

class Lesson {
  final String id;
  final String title;
  final int pageNumber;
  final String? audioUrl;
  final List<Sentence> sentences;
  final List<Word> words;

  Lesson({
    required this.id,
    required this.title,
    required this.pageNumber,
    this.audioUrl,
    required this.sentences,
    required this.words,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    pageNumber: json['page_number'] ?? 0,
    audioUrl: json['audio_url'],
    sentences: (json['sentences'] as List?)?.map((e) => Sentence.fromJson(e)).toList() ?? [],
    words: (json['words'] as List?)?.map((e) => Word.fromJson(e)).toList() ?? [],
  );
}

class Sentence {
  final String id;
  final String english;
  final String chinese;
  final int order;
  final double startTime;
  final double endTime;

  Sentence({
    required this.id,
    required this.english,
    required this.chinese,
    required this.order,
    required this.startTime,
    required this.endTime,
  });

  factory Sentence.fromJson(Map<String, dynamic> json) => Sentence(
    id: json['id'] ?? '',
    english: json['english'] ?? '',
    chinese: json['chinese'] ?? '',
    order: json['order'] ?? 0,
    startTime: (json['start_time'] ?? 0).toDouble(),
    endTime: (json['end_time'] ?? 0).toDouble(),
  );
}

class Word {
  final String id;
  final String word;
  final String phonetic;
  final String phoneticUs;
  final String meaning;
  final String partOfSpeech;
  final String? exampleEn;
  final String? exampleZh;
  final String? audioUrl;
  final String? audioUrlUs;

  Word({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.phoneticUs,
    required this.meaning,
    required this.partOfSpeech,
    this.exampleEn,
    this.exampleZh,
    this.audioUrl,
    this.audioUrlUs,
  });

  factory Word.fromJson(Map<String, dynamic> json) => Word(
    id: json['id'] ?? '',
    word: json['word'] ?? '',
    phonetic: json['phonetic'] ?? '',
    phoneticUs: json['phonetic_us'] ?? '',
    meaning: json['meaning'] ?? '',
    partOfSpeech: json['part_of_speech'] ?? '',
    exampleEn: json['example_en'],
    exampleZh: json['example_zh'],
    audioUrl: json['audio_url'],
    audioUrlUs: json['audio_url_us'],
  );
}

class PronunciationRecord {
  final String id;
  final String sentenceId;
  final int score;
  final int accuracy;
  final int fluency;
  final int completeness;
  final int intonation;
  final String audioUrl;
  final DateTime createdAt;
  final List<WordResult> wordResults;

  PronunciationRecord({
    required this.id,
    required this.sentenceId,
    required this.score,
    required this.accuracy,
    required this.fluency,
    required this.completeness,
    required this.intonation,
    required this.audioUrl,
    required this.createdAt,
    required this.wordResults,
  });
}

class StudyTask {
  final String id;
  final String title;
  final String type; // textbook / pronunciation / vocabulary / listening
  final String? targetId;
  final bool completed;

  StudyTask({required this.id, required this.title, required this.type, this.targetId, required this.completed});
}

class DailyCheckIn {
  final DateTime date;
  final bool checked;
  final bool makeupAvailable;

  DailyCheckIn({required this.date, required this.checked, required this.makeupAvailable});
}

class Badge {
  final String id;
  final String name;
  final String icon;
  final String description;
  final bool unlocked;
  final DateTime? unlockedAt;

  Badge({required this.id, required this.name, required this.icon, required this.description, required this.unlocked, this.unlockedAt});
}

class StudyReport {
  final DateTime date;
  final int totalMinutes;
  final int completeTasks;
  final int totalTasks;
  final int checkInDays;
  final Map<String, int> moduleMinutes; // textbook/pronunciation/...

  StudyReport({
    required this.date,
    required this.totalMinutes,
    required this.completeTasks,
    required this.totalTasks,
    required this.checkInDays,
    required this.moduleMinutes,
  });
}

class ListeningMaterial {
  final String id;
  final String title;
  final String audioUrl;
  final String level; // beginner / basic / advanced / high
  final String type; // song / story / passage
  final String? transcript;
  final String? imageUrl;
  final List<ListeningQuestion>? questions;

  ListeningMaterial({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.level,
    required this.type,
    this.transcript,
    this.imageUrl,
    this.questions,
  });
}

class ListeningQuestion {
  final int order;
  final String question;
  final List<String> options;
  final int correctIndex;

  ListeningQuestion({required this.order, required this.question, required this.options, required this.correctIndex});
}

class Scenario {
  final String id;
  final String name;
  final String icon;
  final String description;
  final String level;
  final double progress;

  Scenario({required this.id, required this.name, required this.icon, required this.description, required this.level, required this.progress});
}

class Assessment {
  final String id;
  final String title;
  final int totalScore;
  final int userScore;
  final int durationMinutes;
  final String status; // pending / completed / expired
  final DateTime deadline;

  Assessment({required this.id, required this.title, required this.totalScore, required this.userScore, required this.durationMinutes, required this.status, required this.deadline});
}
