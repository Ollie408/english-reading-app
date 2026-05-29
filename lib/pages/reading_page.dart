import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:translator/translator.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';

class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key});

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  String _content = "請點擊上方按鈕上傳 .txt 檔案或直接貼上文字以開始閱讀。";
  List<String> _words = [];
  List<String> _sentences = [];
  
  bool _isLoading = false;
  bool _isSentenceMode = false;
  
  String? _fullTranslation;
  final Map<int, String> _sentenceTranslations = {};
  
  final GoogleTranslator _translator = GoogleTranslator();

  Future<void> _pickTextFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: true, 
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _isLoading = true;
      });

      await Future.delayed(const Duration(milliseconds: 100));

      try {
        String text = utf8.decode(result.files.single.bytes!);
        _processText(text);
      } catch (e) {
        setState(() {
          _content = "檔案讀取失敗！請確保您的 txt 檔案是「UTF-8 編碼」。";
          _isLoading = false;
        });
      }
    }
  }

  void _showPasteDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('貼上文章'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: '請在此貼上英文文章...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _processText(controller.text.trim());
              }
            },
            child: const Text('確認'),
          ),
        ],
      ),
    );
  }

  void _processText(String text) {
    setState(() {
      _content = text;
      _words = text.split(RegExp(r'\s+'));
      
      // 簡單的句號分割 (考慮縮寫等可能不完美，但符合基本需求)
      _sentences = text.split(RegExp(r'(?<=[.!?])\s+')).where((s) => s.trim().isNotEmpty).toList();
      
      _fullTranslation = null;
      _sentenceTranslations.clear();
      _isLoading = false;
    });
  }

  String _findSentenceContext(String targetWord, int index) {
    int start = index;
    int end = index;

    while (start > 0 && !['.', '?', '!'].any((p) => _words[start - 1].contains(p))) {
      start--;
    }
    while (end < _words.length - 1 && !['.', '?', '!'].any((p) => _words[end].contains(p))) {
      end++;
    }

    return _words.sublist(start, end + 1).join(' ');
  }

  Future<void> _handleWordClick(String word, String contextStr) async {
    final cleanWord = word.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (cleanWord.isEmpty) return;

    await DatabaseService.instance.saveVocabulary(cleanWord, contextStr);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已將 "$cleanWord" 加入筆記本！'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    final String searchWord = Uri.encodeComponent(cleanWord);
    final Uri url = Uri.parse('https://dictionary.cambridge.org/dictionary/english-chinese-traditional/$searchWord');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('無法開啟網址: $url');
    }
  }

  Future<void> _translateFullArticle() async {
    setState(() => _isLoading = true);
    try {
      final t = await _translator.translate(_content, from: 'en', to: 'zh-tw');
      setState(() => _fullTranslation = t.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('翻譯失敗，請確認網路連線或使用 Windows 版。')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _translateSentence(int index) async {
    try {
      final t = await _translator.translate(_sentences[index], from: 'en', to: 'zh-tw');
      setState(() => _sentenceTranslations[index] = t.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('翻譯失敗。')));
      }
    }
  }

  Widget _buildFullTextMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 4.0,
              runSpacing: 4.0,
              children: List.generate(_words.length, (index) {
                final word = _words[index];
                return GestureDetector(
                  onTap: () {
                    final contextStr = _findSentenceContext(word, index);
                    _handleWordClick(word.replaceAll(RegExp(r'[.,!?"]'), ''), contextStr);
                  },
                  child: Text(
                    word,
                    style: const TextStyle(fontSize: 18, height: 1.5, color: Colors.black87),
                  ),
                );
              }),
            ),
          ),
        ),
        if (_fullTranslation != null)
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.deepPurple.shade50,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.translate, color: Colors.deepPurple),
                        SizedBox(width: 8),
                        Text('整篇翻譯', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_fullTranslation!, style: const TextStyle(fontSize: 16, height: 1.5)),
                  ],
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _translateFullArticle,
              icon: const Icon(Icons.translate),
              label: const Text('翻譯整篇文章'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ),
      ],
    );
  }

  Widget _buildSentenceMode() {
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: _sentences.length,
      separatorBuilder: (context, index) => const Divider(height: 32),
      itemBuilder: (context, index) {
        final sentence = _sentences[index];
        final sentenceWords = sentence.split(RegExp(r'\s+'));
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 4.0,
              runSpacing: 4.0,
              children: sentenceWords.map((word) {
                return GestureDetector(
                  onTap: () => _handleWordClick(word.replaceAll(RegExp(r'[.,!?"]'), ''), sentence),
                  child: Text(
                    word,
                    style: const TextStyle(fontSize: 18, height: 1.5, color: Colors.black87),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.volume_up, color: Colors.blue),
                  onPressed: () => TtsService.instance.speak(sentence),
                  tooltip: '發音',
                ),
                if (_sentenceTranslations[index] == null)
                  TextButton.icon(
                    icon: const Icon(Icons.translate, color: Colors.deepPurple),
                    label: const Text('翻譯此句'),
                    onPressed: () => _translateSentence(index),
                  ),
              ],
            ),
            if (_sentenceTranslations[index] != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _sentenceTranslations[index]!,
                  style: TextStyle(fontSize: 16, color: Colors.green.shade800),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('閱讀區'),
        actions: [
          IconButton(
            icon: const Icon(Icons.paste),
            onPressed: _showPasteDialog,
            tooltip: '貼上文章',
          ),
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: _pickTextFile,
            tooltip: '上傳 txt',
          ),
          if (_words.isNotEmpty)
            IconButton(
              icon: Icon(_isSentenceMode ? Icons.view_headline : Icons.view_list),
              onPressed: () {
                setState(() {
                  _isSentenceMode = !_isSentenceMode;
                });
              },
              tooltip: _isSentenceMode ? '切換為整篇模式' : '切換為逐句模式',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _words.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(_content, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
                  ),
                )
              : _isSentenceMode
                  ? _buildSentenceMode()
                  : _buildFullTextMode(),
    );
  }
}
