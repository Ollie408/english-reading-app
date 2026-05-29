import 'dart:math';
import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';

class SpellingQuizPage extends StatefulWidget {
  const SpellingQuizPage({super.key});

  @override
  State<SpellingQuizPage> createState() => _SpellingQuizPageState();
}

class _SpellingQuizPageState extends State<SpellingQuizPage> {
  List<Vocabulary> _vocabularies = [];
  bool _isLoading = true;
  Vocabulary? _currentVocab;
  
  int _score = 0;
  int _totalQuestions = 0;
  bool _showResult = false;
  String _resultMessage = "";
  
  final Random _random = Random();
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVocabularies();
  }

  String _getFullMeaning(Vocabulary v) {
    List<String> allMeanings = [];
    if (v.translation != null && v.translation!.isNotEmpty) {
      allMeanings.add(v.translation!);
    }
    allMeanings.addAll(v.additionalMeanings);
    return allMeanings.join(' / ');
  }

  Future<void> _loadVocabularies() async {
    final list = await DatabaseService.instance.getAllVocabularies();
    // 只取出有翻譯的單字
    _vocabularies = list.where((v) => _getFullMeaning(v).isNotEmpty).toList();
    
    setState(() {
      _isLoading = false;
    });

    if (_vocabularies.isNotEmpty) {
      _generateQuestion();
    }
  }

  void _generateQuestion() {
    setState(() {
      _showResult = false;
      _textController.clear();
      _currentVocab = _vocabularies[_random.nextInt(_vocabularies.length)];
    });
  }

  String _getWordHint(String word) {
    if (word.length <= 2) return word;
    
    final firstChar = word[0];
    final lastChar = word[word.length - 1];
    final middle = List.filled(word.length - 2, '_').join(' ');
    
    return '$firstChar $middle $lastChar';
  }

  void _checkAnswer() {
    if (_showResult || _currentVocab == null) return;
    
    final input = _textController.text.trim().toLowerCase();
    if (input.isEmpty) return;

    final isCorrect = input == _currentVocab!.word.toLowerCase();
    setState(() {
      _showResult = true;
      _totalQuestions++;
      if (isCorrect) {
        _score++;
        _resultMessage = "答對了！🎉";
      } else {
        _resultMessage = "答錯了！正確拼法是：${_currentVocab!.word}";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('拼寫測驗'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '分數: $_score / $_totalQuestions',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vocabularies.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      '生字本中至少需要 1 個「有中文翻譯」的單字才能開始測驗喔！',
                      style: TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '請聽發音並拼出正確單字：',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _getFullMeaning(_currentVocab!),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: IconButton(
                          icon: const Icon(Icons.volume_up, size: 64, color: Colors.blue),
                          onPressed: () => TtsService.instance.speak(_currentVocab!.word),
                          tooltip: '點擊發音',
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _getWordHint(_currentVocab!.word),
                        style: const TextStyle(fontSize: 36, letterSpacing: 4, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: _textController,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          hintText: '請輸入完整單字...',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: _showResult ? null : _checkAnswer,
                          ),
                        ),
                        style: const TextStyle(fontSize: 24),
                        textAlign: TextAlign.center,
                        onSubmitted: (_) => _showResult ? null : _checkAnswer(),
                        enabled: !_showResult,
                        autofocus: true,
                      ),
                      const SizedBox(height: 24),
                      if (_showResult) ...[
                        Text(
                          _resultMessage,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _resultMessage.contains('答對') ? Colors.green : Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _generateQuestion,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('下一題'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple.shade100,
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
    );
  }
}
