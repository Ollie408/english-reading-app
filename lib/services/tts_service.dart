import 'dart:convert';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TtsService {
  static final TtsService instance = TtsService._init();
  final FlutterTts _flutterTts = FlutterTts();
  late SharedPreferences _prefs;
  
  List<Map<dynamic, dynamic>> availableVoices = [];
  Map<dynamic, dynamic>? currentVoice;
  
  bool _isInitialized = false;

  TtsService._init();

  Future<void> init() async {
    if (_isInitialized) return;
    _prefs = await SharedPreferences.getInstance();
    
    // 設定預設速率
    await _flutterTts.setSpeechRate(0.5);

    // 取得所有可用語音
    final voices = await _flutterTts.getVoices;
    if (voices != null) {
      // 過濾出英文相關的語音
      availableVoices = List<Map<dynamic, dynamic>>.from(voices)
          .where((v) => v['locale'].toString().startsWith('en'))
          .toList();
    }

    // 嘗試從本地儲存讀取設定的語音
    final savedVoiceStr = _prefs.getString('selected_voice');
    if (savedVoiceStr != null) {
      try {
        currentVoice = jsonDecode(savedVoiceStr);
        await _flutterTts.setVoice({
          "name": currentVoice!['name'],
          "locale": currentVoice!['locale']
        });
      } catch (e) {
        // 解析錯誤時重置
        currentVoice = null;
      }
    }

    // 如果沒有儲存設定，預設選擇美式英文 (如果有)
    if (currentVoice == null && availableVoices.isNotEmpty) {
      currentVoice = availableVoices.firstWhere(
        (v) => v['locale'] == 'en-US',
        orElse: () => availableVoices.first,
      );
      await setVoice(currentVoice!);
    }

    _isInitialized = true;
  }

  Future<void> setVoice(Map<dynamic, dynamic> voice) async {
    currentVoice = voice;
    await _flutterTts.setVoice({
      "name": voice['name'],
      "locale": voice['locale']
    });
    // 儲存設定
    await _prefs.setString('selected_voice', jsonEncode(voice));
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    await _flutterTts.speak(text);
  }
}
