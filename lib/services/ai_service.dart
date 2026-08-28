import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class Question {
  final String text;
  final List<String> options;
  final int correctOptionIndex;

  Question({
    required this.text,
    required this.options,
    required this.correctOptionIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      text: json['question'],
      options: List<String>.from(json['options']),
      correctOptionIndex: json['correctOptionIndex'],
    );
  }
}

class AIService {
  // Şimdilik test için boş/sabit atanmıştır. Gerçekte ebeveyn panelinden alınmalıdır.
  static const String _apiKey = 'YOUR_GEMINI_API_KEY'; 

  static Future<List<Question>> generateQuestions(String textToRead) async {
    // Gerçek API çağrısı öncesi, API anahtarı boşsa sahte (dummy) veri döneriz
    if (_apiKey == 'YOUR_GEMINI_API_KEY' || _apiKey.isEmpty) {
      await Future.delayed(const Duration(seconds: 2)); // Sahte gecikme
      return [
        Question(
          text: 'Tavşanın adı neydi?',
          options: ['Pamuk', 'Tarçın', 'Köpük', 'Zeytin'],
          correctOptionIndex: 0,
        ),
        Question(
          text: 'Pamuk ne bulmak için yola çıkardı?',
          options: ['Elma', 'Havuç', 'Ceviz', 'Lahana'],
          correctOptionIndex: 1,
        ),
        // Şimdilik 2 soru yeterli (test için), gerçekte 5 soru gelecek.
      ];
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

      final prompt = '''
      Aşağıdaki metni okuyan bir çocuk için okuduğunu anlama seviyesini ölçecek 5 adet çoktan seçmeli soru hazırla.
      Çıktı formatı kesinlikle sadece ve sadece JSON olmalıdır. Başka hiçbir açıklama yazma.
      Format:
      [
        {
          "question": "Soru metni",
          "options": ["A şıkkı", "B şıkkı", "C şıkkı", "D şıkkı"],
          "correctOptionIndex": 0
        }
      ]
      
      Metin:
      $textToRead
      ''';

      final response = await model.generateContent([Content.text(prompt)]);
      
      if (response.text != null) {
        // AI bazen markdown (```json ... ```) içinde dönebiliyor. Onu temizliyoruz.
        String jsonText = response.text!.replaceAll('```json', '').replaceAll('```', '').trim();
        List<dynamic> jsonList = jsonDecode(jsonText);
        return jsonList.map((q) => Question.fromJson(q)).toList();
      }
      return [];
    } catch (e) {
      print('AI Hatası: $e');
      return [];
    }
  }
}
