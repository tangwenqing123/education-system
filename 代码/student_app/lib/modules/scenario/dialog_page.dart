import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

class DialogPage extends ConsumerStatefulWidget {
  final String sceneId;
  const DialogPage({super.key, required this.sceneId});

  @override
  ConsumerState<DialogPage> createState() => _DialogPageState();
}

class _DialogPageState extends ConsumerState<DialogPage> {
  final _messages = <Map<String, dynamic>>[];
  StreamSubscription? _dialogSubscription;
  bool _isRecording = false;
  bool _isAiThinking = false;

  @override
  void initState() {
    super.initState();
    _startDialog();
  }

  Future<void> _startDialog() async {
    setState(() => _isAiThinking = true);

    final ai = ref.read(aiEngineProvider);
    final stream = ai.startConversation(
      sceneId: widget.sceneId,
      userLevel: 'beginner',
    );

    _dialogSubscription = stream.listen((turn) {
      if (turn.type == 'waiting_user') {
        setState(() => _isAiThinking = false);
      } else {
        setState(() {
          _messages.add({
            'role': turn.type == 'ai_speech' ? 'ai' : (turn.type == 'correction' ? 'correction' : 'ai'),
            'text': turn.text,
            'emotion': turn.emotion ?? '',
            'time': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
            'detail': turn.grammarErrors?.isNotEmpty == true ? turn.grammarErrors!.first.explanation : null,
          });
        });
      }
    });
  }

  @override
  void dispose() {
    _dialogSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('情景对话 - ${widget.sceneId}')),
      body: Column(
        children: [
          // 对话列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isAiThinking ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        SizedBox(width: 8),
                        Text('AI 思考中...', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return _buildMessage(_messages[i]);
              },
            ),
          ),

          // 底部输入
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: '输入回答...', border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onLongPressStart: (_) => setState(() => _isRecording = true),
                  onLongPressEnd: (_) => setState(() => _isRecording = false),
                  child: Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: _isRecording ? Colors.red : Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_isRecording ? Icons.stop : Icons.mic, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> msg) {
    final role = msg['role'] as String;
    final text = msg['text'] as String;

    if (role == 'correction') {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.orange, size: 16),
                const SizedBox(width: 4),
                const Text('语法纠正', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 4),
            Text(text, style: const TextStyle(fontSize: 15)),
            if (msg['detail'] != null)
              Text(msg['detail'] as String, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      );
    }

    final isAi = role == 'ai';
    return Align(
      alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isAi ? Colors.white : Colors.blue,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isAi ? const Radius.circular(4) : const Radius.circular(16),
            bottomRight: isAi ? const Radius.circular(16) : const Radius.circular(4),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(fontSize: 15, color: isAi ? Colors.black87 : Colors.white)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isAi) const Icon(Icons.volume_up, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(msg['time'] as String,
                    style: TextStyle(fontSize: 11, color: isAi ? Colors.grey : Colors.white70)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
