import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translator/translator.dart';
import 'package:http/http.dart' as http;
import '../models/vocabulary.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  late SharedPreferences _prefs;
  bool _isInitialized = false;
  final GoogleTranslator _translator = GoogleTranslator();

  DatabaseService._init();

  Future<void> init() async {
    if (_isInitialized) return;
    _prefs = await SharedPreferences.getInstance();
    _isInitialized = true;
  }

  Future<void> saveVocabulary(String word, String sentence) async {
    final vocabList = await getAllVocabularies();
    
    // 嘗試取得翻譯
    String? translation;
    try {
      final t = await _translator.translate(word, from: 'en', to: 'zh-tw');
      translation = t.text;
    } catch (e) {
      // 網頁版 CORS 錯誤或其他連線錯誤時忽略翻譯
    }

    // 嘗試取得詞性
    String? partOfSpeech;
    try {
      final url = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> jsonResp = jsonDecode(response.body);
        if (jsonResp.isNotEmpty && jsonResp[0]['meanings'] != null) {
          final List<dynamic> meanings = jsonResp[0]['meanings'];
          if (meanings.isNotEmpty) {
            // 將所有的詞性串接起來，例如 "noun, verb"
            partOfSpeech = meanings.map((m) => m['partOfSpeech'].toString()).toSet().join(', ');
          }
        }
      }
    } catch (e) {
      // 忽略錯誤
    }

    final vocab = Vocabulary(
      id: DateTime.now().millisecondsSinceEpoch,
      word: word,
      sentence: sentence,
      translation: translation,
      partOfSpeech: partOfSpeech,
      createdAt: DateTime.now(),
    );
    
    vocabList.add(vocab);
    await _saveToPrefs(vocabList);
  }

  Future<void> updateVocabulary(Vocabulary updatedVocab) async {
    final vocabList = await getAllVocabularies();
    final index = vocabList.indexWhere((v) => v.id == updatedVocab.id);
    if (index != -1) {
      vocabList[index] = updatedVocab;
      await _saveToPrefs(vocabList);
    }
  }

  Future<List<Vocabulary>> getAllVocabularies() async {
    final String? data = _prefs.getString('vocabularies');
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    final List<Vocabulary> vocabList = jsonList.map((json) => Vocabulary.fromJson(json)).toList();
    
    // Sort by createdAt descending
    vocabList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return vocabList;
  }

  Future<void> deleteVocabulary(int id) async {
    final vocabList = await getAllVocabularies();
    vocabList.removeWhere((vocab) => vocab.id == id);
    await _saveToPrefs(vocabList);
  }

  Future<void> _saveToPrefs(List<Vocabulary> vocabList) async {
    final String data = jsonEncode(vocabList.map((v) => v.toJson()).toList());
    await _prefs.setString('vocabularies', data);
  }
}
