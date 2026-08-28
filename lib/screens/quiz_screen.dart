import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import 'package:flutter/services.dart';

class QuizScreen extends StatefulWidget {
  final String readText;

  const QuizScreen({super.key, required this.readText});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _isLoading = true;
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  bool? _isLastAnswerCorrect;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final questions = await AIService.generateQuestions(widget.readText);
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  void _answerQuestion(int selectedIndex) {
    bool isCorrect = selectedIndex == _questions[_currentQuestionIndex].correctOptionIndex;
    
    setState(() {
      _isLastAnswerCorrect = isCorrect;
      if (isCorrect) {
        _correctAnswers++;
      }
    });

    // 1 saniye bekleyip diğer soruya geçiyoruz
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        if (_currentQuestionIndex < _questions.length - 1) {
          setState(() {
            _currentQuestionIndex++;
            _isLastAnswerCorrect = null;
          });
        } else {
          _showResult();
        }
      }
    });
  }

  void _showResult() {
    bool passed = _correctAnswers == _questions.length;

    showDialog(
      context: context,
      barrierDismissible: false, // Kullanıcının dışarı tıklayıp kapatmasını engeller
      builder: (context) {
        return AlertDialog(
          title: Text(passed ? 'Tebrikler!' : 'Tekrar Dene'),
          content: Text(
            passed 
              ? 'Tüm soruları doğru bildin! Uygulamadan çıkabilirsin.' 
              : '$_correctAnswers / ${_questions.length} doğru yaptın. Uygulamadan çıkmak için hepsini doğru bilmelisin.',
          ),
          actions: [
            if (!passed)
              TextButton(
                onPressed: () {
                  // Başa dön ve tekrar okusun/çözsün
                  Navigator.pop(context); // Dialogu kapat
                  Navigator.pop(context); // Ana ekrana veya okumaya geri at
                },
                child: const Text('Başa Dön'),
              ),
            if (passed)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  // Başarılı! Uygulamayı kapat veya kilit mekanizmasını serbest bırak.
                  // Şimdilik SystemNavigator ile uygulamadan çıkış yapıyoruz.
                  SystemNavigator.pop();
                },
                child: const Text('Çıkış Yap'),
              )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sınav anında geri tuşunu tamamen engelliyoruz
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Soruları Yanıtla'),
          automaticallyImplyLeading: false,
        ),
        body: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Yapay Zeka soruları hazırlıyor...'),
                  ],
                ),
              )
            : _questions.isEmpty
                ? const Center(child: Text('Soru üretilemedi.'))
                : _buildQuizBody(),
      ),
    );
  }

  Widget _buildQuizBody() {
    final question = _questions[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Soru ${_currentQuestionIndex + 1} / ${_questions.length}',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Text(
            question.text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          ...List.generate(question.options.length, (index) {
            Color buttonColor = Colors.white;
            if (_isLastAnswerCorrect != null) {
              if (index == question.correctOptionIndex) {
                buttonColor = Colors.green.shade100; // Doğru cevap
              } else if (index != question.correctOptionIndex && _isLastAnswerCorrect == false) {
                buttonColor = Colors.red.shade100; // Yanlış seçilen
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: _isLastAnswerCorrect == null 
                  ? () => _answerQuestion(index) 
                  : null,
                child: Text(
                  question.options[index],
                  style: const TextStyle(fontSize: 18, color: Colors.black87),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
