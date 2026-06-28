import 'dart:async';
import 'ai_engine.dart';

/// Mock AI 引擎 — 返回模拟数据，让你不接真实 AI 也能看到完整 App 效果
class MockAiEngine implements IAiEngine {
  @override
  Future<AsrResult> recognizeSpeech({
    required String audioFilePath,
    String language = 'en',
    int sampleRate = 16000,
  }) async {
    // 模拟延时（像在真实调用 AI）
    await Future.delayed(const Duration(milliseconds: 800));
    
    return AsrResult(
      text: 'This is an apple.',
      confidence: 0.94,
      words: [
        WordTimestamp(word: 'This', start: 0.0, end: 0.3),
        WordTimestamp(word: 'is', start: 0.3, end: 0.5),
        WordTimestamp(word: 'an', start: 0.5, end: 0.7),
        WordTimestamp(word: 'apple', start: 0.7, end: 1.2),
      ],
      duration: 1.2,
    );
  }

  @override
  Future<PronunciationResult> evaluatePronunciation({
    required String audioFilePath,
    required String referenceText,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    return PronunciationResult(
      overallScore: 85,
      dimensions: PronunciationDimensions(
        accuracy: 82,
        fluency: 90,
        completeness: 88,
        intonation: 78,
      ),
      wordResults: [
        WordResult(
          word: 'This', status: WordStatus.correct, score: 95,
          phonemes: [
            PhonemeResult(phoneme: '/θ/', status: PhonemeStatus.correct),
            PhonemeResult(phoneme: '/ɪ/', status: PhonemeStatus.correct),
            PhonemeResult(phoneme: '/s/', status: PhonemeStatus.correct),
          ],
          suggestion: '',
        ),
        WordResult(
          word: 'is', status: WordStatus.correct, score: 92,
          phonemes: [
            PhonemeResult(phoneme: '/ɪ/', status: PhonemeStatus.correct),
            PhonemeResult(phoneme: '/z/', status: PhonemeStatus.correct),
          ],
          suggestion: '',
        ),
        WordResult(
          word: 'a', status: WordStatus.error, score: 65,
          phonemes: [
            PhonemeResult(phoneme: '/ə/', status: PhonemeStatus.wrong, actual: '/eɪ/'),
          ],
          suggestion: '/ə/ 发音要短促，不要发成 /eɪ/',
        ),
        WordResult(
          word: 'apple', status: WordStatus.correct, score: 88,
          phonemes: [
            PhonemeResult(phoneme: '/æ/', status: PhonemeStatus.correct),
            PhonemeResult(phoneme: '/p/', status: PhonemeStatus.correct),
            PhonemeResult(phoneme: '/l/', status: PhonemeStatus.correct),
          ],
          suggestion: '',
        ),
      ],
      errorDistribution: ErrorDistribution(
        consonant: 0, vowel: 1, liaison: 0, stress: 1,
      ),
      weakPhonemes: ['/ə/', '/ð/'],
      overallSuggestion: '注意冠词 "a" 的弱读发音，'
          '舌尖轻触下齿，短促发声 /ə/。\n'
          '建议多练习以 "a" 开头的短语：a book, a cat, a dog。',
    );
  }

  @override
  Stream<DialogTurn> startConversation({
    required String sceneId,
    required String userLevel,
    List<DialogTurn> history = const [],
  }) async* {
    final conversations = <String, List<Map<String, String>>>{
      'shopping': [
        {'role': 'ai', 'text': 'Welcome to our store! Can I help you find something?', 'emotion': 'friendly'},
        {'role': 'user', 'text': 'I looking for a T-shirt.'},
        {'role': 'correction', 'text': '→ I am looking for a T-shirt.', 'detail': 'missing "am"'},
        {'role': 'ai', 'text': 'Sure! What size do you need?', 'emotion': 'helpful'},
        {'role': 'user', 'text': 'Large, please.'},
        {'role': 'ai', 'text': 'Here you are. Would you like to try it on?', 'emotion': 'polite'},
      ],
      'restaurant': [
        {'role': 'ai', 'text': 'Good evening! Table for one?', 'emotion': 'friendly'},
        {'role': 'user', 'text': 'Yes, please.'},
        {'role': 'ai', 'text': 'Right this way. Here is the menu.', 'emotion': 'polite'},
      ],
      'school': [
        {'role': 'ai', 'text': 'Good morning class! Today we will learn about animals.', 'emotion': 'cheerful'},
      ],
    };

    final dialog = conversations[sceneId] ?? conversations['shopping']!;
    
    for (final turn in dialog) {
      await Future.delayed(const Duration(milliseconds: 1200));

      if (turn['role'] == 'ai') {
        yield DialogTurn(
          type: 'ai_speech',
          text: turn['text']!,
          emotion: turn['emotion'] ?? 'neutral',
        );
        yield DialogTurn(type: 'waiting_user', text: '');
      } else if (turn['role'] == 'correction') {
        yield DialogTurn(
          type: 'correction',
          text: turn['text']!,
          grammarErrors: [
            GrammarError(
              start: 0, end: 10,
              original: turn['text']!.split('→ ').last.split(',').first,
              suggestion: turn['text']!.split('→ ').last.split(',').first,
              type: 'grammar',
              explanation: turn['detail'] ?? '',
            ),
          ],
        );
      }
    }
  }

  @override
  Future<GrammarResult> checkGrammar(String text) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (text.contains('goed')) {
      return GrammarResult(
        hasError: true,
        errors: [
          GrammarError(
            start: text.indexOf('goed'), end: text.indexOf('goed') + 4,
            original: 'goed',
            suggestion: 'went',
            type: 'verb_tense',
            explanation: 'go 的过去式是不规则变化：go → went → gone',
          ),
        ],
        overallScore: 70,
      );
    }

    return GrammarResult(hasError: false, errors: [], overallScore: 95);
  }

  @override
  Future<List<Recommendation>> recommend({
    required String userId,
    required int studyDays,
    required List<String> weakPoints,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    return [
      Recommendation(
        type: 'review',
        title: '复习 Unit 3 单词',
        reason: '3天未复习，共8个单词',
        targetId: 'u3',
      ),
      Recommendation(
        type: 'practice',
        title: '跟读训练：Unit 3 Lesson 1',
        reason: '薄弱音素 /θ/ /ð/ 需要加强',
        targetId: 'l1',
      ),
      Recommendation(
        type: 'new',
        title: '新内容：Unit 4 课文',
        reason: '已完成 Unit 3，建议进入下一单元',
        targetId: 'u4',
      ),
    ];
  }
}
