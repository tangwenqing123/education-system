/// AI 引擎统一接口定义
/// 你需要在你的代码中实现这个接口

abstract class IAiEngine {
  /// 1. ASR 语音识别
  /// [audioFilePath]: 录音文件路径
  /// 返回: 识别文本 + 置信度 + 逐词时间戳
  Future<AsrResult> recognizeSpeech({
    required String audioFilePath,
    String language = 'en',
    int sampleRate = 16000,
  });

  /// 2. 口语评测（四维打分 + 音素级纠错）
  /// [audioFilePath]: 用户录音
  /// [referenceText]: 标准参考文本
  /// 返回: 总分 + 四维分数 + 逐词音素级结果 + 建议
  Future<PronunciationResult> evaluatePronunciation({
    required String audioFilePath,
    required String referenceText,
  });

  /// 3. 情景对话（流式）
  /// [sceneId]: 场景ID
  /// [userLevel]: 用户等级
  /// [history]: 历史对话
  /// 返回: 流式对话事件
  Stream<DialogTurn> startConversation({
    required String sceneId,
    required String userLevel,
    List<DialogTurn> history = const [],
  });

  /// 4. 语法纠错
  Future<GrammarResult> checkGrammar(String text);

  /// 5. 学习推荐
  Future<List<Recommendation>> recommend({
    required String userId,
    required int studyDays,
    required List<String> weakPoints,
  });
}

// ========== 返回类型定义 ==========

class AsrResult {
  final String text;
  final double confidence;
  final List<WordTimestamp> words;
  final double duration;

  AsrResult({
    required this.text,
    required this.confidence,
    required this.words,
    required this.duration,
  });
}

class WordTimestamp {
  final String word;
  final double start;
  final double end;

  WordTimestamp({required this.word, required this.start, required this.end});
}

class PronunciationResult {
  final int overallScore;
  final PronunciationDimensions dimensions;
  final List<WordResult> wordResults;
  final ErrorDistribution errorDistribution;
  final List<String> weakPhonemes;
  final String overallSuggestion;

  PronunciationResult({
    required this.overallScore,
    required this.dimensions,
    required this.wordResults,
    required this.errorDistribution,
    required this.weakPhonemes,
    required this.overallSuggestion,
  });
}

class PronunciationDimensions {
  final int accuracy;
  final int fluency;
  final int completeness;
  final int intonation;

  PronunciationDimensions({
    required this.accuracy,
    required this.fluency,
    required this.completeness,
    required this.intonation,
  });
}

class WordResult {
  final String word;
  final WordStatus status;
  final int score;
  final List<PhonemeResult> phonemes;
  final String suggestion;

  WordResult({
    required this.word,
    required this.status,
    required this.score,
    required this.phonemes,
    required this.suggestion,
  });
}

enum WordStatus { correct, error, omission, addition }

class PhonemeResult {
  final String phoneme;
  final PhonemeStatus status;
  final String? actual;

  PhonemeResult({required this.phoneme, required this.status, this.actual});
}

enum PhonemeStatus { correct, wrong, missed }

class ErrorDistribution {
  final int consonant;
  final int vowel;
  final int liaison;
  final int stress;

  ErrorDistribution({
    required this.consonant,
    required this.vowel,
    required this.liaison,
    required this.stress,
  });
}

class DialogTurn {
  final String type; // ai_speech, user_speech, correction, waiting_user
  final String text;
  final String? audioUrl;
  final String? emotion;
  final List<GrammarError>? grammarErrors;

  DialogTurn({
    required this.type,
    required this.text,
    this.audioUrl,
    this.emotion,
    this.grammarErrors,
  });
}

class GrammarResult {
  final bool hasError;
  final List<GrammarError> errors;
  final int overallScore;

  GrammarResult({
    required this.hasError,
    required this.errors,
    required this.overallScore,
  });
}

class GrammarError {
  final int start;
  final int end;
  final String original;
  final String suggestion;
  final String type;
  final String explanation;

  GrammarError({
    required this.start,
    required this.end,
    required this.original,
    required this.suggestion,
    required this.type,
    required this.explanation,
  });
}

class Recommendation {
  final String type; // review, practice, new
  final String title;
  final String reason;
  final String? targetId;

  Recommendation({
    required this.type,
    required this.title,
    required this.reason,
    this.targetId,
  });
}
