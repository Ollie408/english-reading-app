import 'dart:math';
import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Vocabulary> _vocabularies = [];
  bool _isLoading = true;
  Vocabulary? _currentVocab;
  List<String> _options = [];
  int _score = 0;
  int _totalQuestions = 0;
  bool _showResult = false;
  String _resultMessage = "";
  final Random _random = Random();
  @override
  void initState() {
    super.initState();
    _loadVocabularies();
  }

  Future<void> _loadVocabularies() async {
    final list = await DatabaseService.instance.getAllVocabularies();
    // 只取出有翻譯的單字
    _vocabularies = list.where((v) => _getFullMeaning(v).isNotEmpty).toList();
    
    setState(() {
      _isLoading = false;
    });

    if (_vocabularies.length >= 4) {
      _generateQuestion();
    }
  }

  String _getFullMeaning(Vocabulary v) {
    List<String> allMeanings = [];
    if (v.translation != null && v.translation!.isNotEmpty) {
      allMeanings.add(v.translation!);
    }
    allMeanings.addAll(v.additionalMeanings);
    return allMeanings.join(' / ');
  }

  void _generateQuestion() {
    setState(() {
      _showResult = false;
      _currentVocab = _vocabularies[_random.nextInt(_vocabularies.length)];
      
      // 產生選項
      final correctAnswer = _getFullMeaning(_currentVocab!);
      Set<String> optionsSet = {correctAnswer};
      while (optionsSet.length < 4) {
        final randomVocab = _vocabularies[_random.nextInt(_vocabularies.length)];
        optionsSet.add(_getFullMeaning(randomVocab));
      }
      
      _options = optionsSet.toList();
      _options.shuffle();
    });
  }

  void _checkAnswer(String selectedTranslation) {
    if (_showResult) return;

    final correctAnswer = _getFullMeaning(_currentVocab!);
    final isCorrect = selectedTranslation == correctAnswer;
    setState(() {
      _showResult = true;
      _totalQuestions++;
      if (isCorrect) {
        _score++;
        _resultMessage = "答對了！🎉";
      } else {
        _resultMessage = "答錯了！正確答案是：$correctAnswer";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('單字測驗'),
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
          : _vocabularies.length < 4
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      '生字本中至少需要 4 個「有中文翻譯」的單字才能開始測驗喔！請先去閱讀文章並點擊單字吧。',
                      style: TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '請問這個單字的中文意思是？',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              _currentVocab!.word,
                              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.volume_up, size: 36, color: Colors.blue),
                            onPressed: () => TtsService.instance.speak(_currentVocab!.word),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      ..._options.map((option) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                              textStyle: const TextStyle(fontSize: 18),
                            ),
                            onPressed: () => _checkAnswer(option),
                            child: Text(option),
                          ),
                        );
                      }),
                      const SizedBox(height: 20),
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
                        const SizedBox(height: 20),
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
