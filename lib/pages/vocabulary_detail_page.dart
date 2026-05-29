import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';

class VocabularyDetailPage extends StatefulWidget {
  final Vocabulary vocabulary;

  const VocabularyDetailPage({super.key, required this.vocabulary});

  @override
  State<VocabularyDetailPage> createState() => _VocabularyDetailPageState();
}

class _VocabularyDetailPageState extends State<VocabularyDetailPage> {
  late Vocabulary _vocab;
  @override
  void initState() {
    super.initState();
    _vocab = widget.vocabulary;
  }

  Future<void> _showAddMeaningDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新增中文意思'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: '例如：像是'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _vocab.additionalMeanings.add(controller.text.trim());
                  });
                  await DatabaseService.instance.updateVocabulary(_vocab);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('儲存'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddDerivationDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新增詞性變化 / 衍生字'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: '例如：imagination'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _vocab.derivations.add(controller.text.trim());
                  });
                  await DatabaseService.instance.updateVocabulary(_vocab);
                  if (context.mounted) Navigator.pop(context);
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
        title: const Text('單字詳細資料'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 單字標題區塊
            Row(
              children: [
                Expanded(
                  child: Text(
                    _vocab.word,
                    style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, size: 36, color: Colors.blue),
                  onPressed: () => TtsService.instance.speak(_vocab.word),
                ),
              ],
            ),
            
            if (_vocab.partOfSpeech != null && _vocab.partOfSpeech!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _vocab.partOfSpeech!,
                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            const SizedBox(height: 16),
            
            // 主要翻譯與例句
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_vocab.translation != null && _vocab.translation!.isNotEmpty) ...[
                      const Text('主要意思', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(_vocab.translation!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const Divider(height: 24),
                    ],
                    const Text('原文例句', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(_vocab.sentence, style: const TextStyle(fontSize: 16, height: 1.5)),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),

            // 多重字義區塊
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('其他中文意思', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green),
                  onPressed: _showAddMeaningDialog,
                ),
              ],
            ),
            if (_vocab.additionalMeanings.isEmpty)
              const Text('尚無其他意思，點擊右方按鈕新增。', style: TextStyle(color: Colors.grey)),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _vocab.additionalMeanings.map((meaning) {
                return Chip(
                  label: Text(meaning),
                  backgroundColor: Colors.green.shade50,
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () async {
                    setState(() => _vocab.additionalMeanings.remove(meaning));
                    await DatabaseService.instance.updateVocabulary(_vocab);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            // 詞性變化區塊
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('詞性變化 / 衍生字', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.orange),
                  onPressed: _showAddDerivationDialog,
                ),
              ],
            ),
            if (_vocab.derivations.isEmpty)
              const Text('尚無詞性變化，點擊右方按鈕新增。', style: TextStyle(color: Colors.grey)),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _vocab.derivations.map((derivation) {
                return InputChip(
                  label: Text(derivation),
                  backgroundColor: Colors.orange.shade50,
                  avatar: const Icon(Icons.volume_up, size: 16),
                  onPressed: () => TtsService.instance.speak(derivation),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () async {
                    setState(() => _vocab.derivations.remove(derivation));
                    await DatabaseService.instance.updateVocabulary(_vocab);
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                );
              }).toList(),
            ),
            
            // 刪除衍生字的按鈕，ActionChip 的 onDeleted 行為可以做成長按刪除
            const SizedBox(height: 8),
            if (_vocab.derivations.isNotEmpty)
              const Text('(提示：您可以在清單中直接手動刪除多餘的衍生字)', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
