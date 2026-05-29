import 'package:flutter/material.dart';
import 'pages/cover_page.dart';
import 'services/database_service.dart';
import 'services/tts_service.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await DatabaseService.instance.init();
    await TtsService.instance.init();
    runApp(const EnglishReadingApp());
  } catch (e, stackTrace) {
    debugPrint('🔥 Startup Crash Error: $e');
    debugPrint('🔥 Stack Trace: $stackTrace');
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(
            'App Crash:\n$e\n$stackTrace',
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      ),
    ));
  }
}

class EnglishReadingApp extends StatelessWidget {
  const EnglishReadingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'English Reading App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const CoverPage(),
    );
  }
}
