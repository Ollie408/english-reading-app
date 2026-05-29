import 'package:flutter/material.dart';
import 'reading_page.dart';
import 'vocabulary_list_page.dart';
import 'quiz_page.dart';
import 'spelling_quiz_page.dart';

import '../services/tts_service.dart';

class CoverPage extends StatefulWidget {
  const CoverPage({super.key});

  @override
  State<CoverPage> createState() => _CoverPageState();
}

class _CoverPageState extends State<CoverPage> {

  Future<void> _showVoiceSettingsDialog() async {
    final voices = TtsService.instance.availableVoices;
    if (voices.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('找不到可用的語音，請確認系統是否有安裝英文語音包。')),
        );
      }
      return;
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('發音設定'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('請選擇您喜歡的發音人聲：\n(語音來源為您 Windows 系統內建)'),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: voices.length,
                        itemBuilder: (context, index) {
                          final voice = voices[index];
                          final isSelected = TtsService.instance.currentVoice != null &&
                                             TtsService.instance.currentVoice!['name'] == voice['name'];
                          return RadioListTile<String>(
                            title: Text('${voice['name']} (${voice['locale']})'),
                            value: voice['name'],
                            groupValue: TtsService.instance.currentVoice?['name'],
                            onChanged: (value) async {
                              await TtsService.instance.setVoice(voice);
                              setDialogState(() {});
                            },
                            selected: isSelected,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        TtsService.instance.speak("Hello, this is a test of my new voice.");
                      },
                      icon: const Icon(Icons.volume_up),
                      label: const Text('試聽'),
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('完成'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_voice, color: Colors.white, size: 32),
            onPressed: _showVoiceSettingsDialog,
            tooltip: '發音設定',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade200, Colors.deepPurple.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              '英文閱讀與單字學習',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReadingPage()),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('開始閱讀'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const VocabularyListPage()),
                  );
                },
                icon: const Icon(Icons.book, color: Colors.white),
                label: const Text('我的筆記本', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white, width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const QuizPage()),
                  );
                },
                icon: const Icon(Icons.quiz, color: Colors.white),
                label: const Text('單字測驗 (選擇題)', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white, width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SpellingQuizPage()),
                  );
                },
                icon: const Icon(Icons.spellcheck, color: Colors.white),
                label: const Text('拼寫測驗 (填空題)', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white, width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 20),
                ),
              ),
            ],
        ),
      ),
    );
  }
}
