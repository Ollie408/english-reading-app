import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/vocabulary.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';
import 'vocabulary_detail_page.dart';

class VocabularyListPage extends StatefulWidget {
  const VocabularyListPage({super.key});

  @override
  State<VocabularyListPage> createState() => _VocabularyListPageState();
}

class _VocabularyListPageState extends State<VocabularyListPage> {
  List<Vocabulary> _vocabularies = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadVocabularies();
  }

  Future<void> _loadVocabularies() async {
    final list = await DatabaseService.instance.getAllVocabularies();
    setState(() {
      _vocabularies = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteVocabulary(int id, int index) async {
    await DatabaseService.instance.deleteVocabulary(id);
    setState(() {
      _vocabularies.removeAt(index);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已刪除單字')),
      );
    }
  }

  Future<void> _openDictionary(String word) async {
    final String searchWord = Uri.encodeComponent(word);
    final Uri url = Uri.parse('https://dictionary.cambridge.org/dictionary/english-chinese-traditional/$searchWord');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('無法開啟網址: $url');
    }
  }

  Future<void> _showAddDialog() async {
    final wordController = TextEditingController();
    final sentenceController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新增單字'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: wordController,
                decoration: const InputDecoration(labelText: '英文單字'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: sentenceController,
                decoration: const InputDecoration(labelText: '例句 (可留白)'),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (wordController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  setState(() => _isLoading = true);
                  await DatabaseService.instance.saveVocabulary(
                    wordController.text.trim(),
                    sentenceController.text.trim(),
                  );
                  _loadVocabularies();
                }
              },
              child: const Text('儲存'),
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
        title: const Text('我的筆記本'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vocabularies.isEmpty
              ? const Center(
                  child: Text('目前沒有儲存任何單字', style: TextStyle(fontSize: 18)),
                )
              : ListView.builder(
                  itemCount: _vocabularies.length,
                  itemBuilder: (context, index) {
                    final vocab = _vocabularies[index];
                    return Dismissible(
                      key: Key(vocab.id.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        _deleteVocabulary(vocab.id, index);
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      vocab.word,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                    if (vocab.partOfSpeech != null && vocab.partOfSpeech!.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          vocab.partOfSpeech!,
                                          style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.volume_up, color: Colors.blue),
                                onPressed: () => TtsService.instance.speak(vocab.word),
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (vocab.translation != null && vocab.translation!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
                                  child: Text(
                                    vocab.translation!,
                                    style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              Text(
                                vocab.sentence,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => VocabularyDetailPage(vocabulary: vocab)),
                            );
                            _loadVocabularies(); // 返回後重新讀取最新資料
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: '手動新增單字',
        child: const Icon(Icons.add),
      ),
    );
  }
}
