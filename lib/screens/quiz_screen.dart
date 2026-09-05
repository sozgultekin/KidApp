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
      if (isCorrect) _correctAnswers++;
    });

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
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            passed ? 'Tebrikler! 🎉' : 'Tekrar Dene 😢',
            style: TextStyle(
              color: passed ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passed ? Icons.emoji_events : Icons.refresh,
                size: 80,
                color: passed ? Colors.amber : Colors.orange,
              ),
              const SizedBox(height: 20),
              Text(
                passed 
                  ? 'Tüm soruları doğru bildin! Uygulamadan çıkabilirsin.' 
                  : '$_correctAnswers / ${_questions.length} doğru yaptın. Uygulamadan çıkmak için hepsini doğru bilmelisin.',
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            if (!passed)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.menu_book),
                label: const Text('Kitaba Dön', style: TextStyle(fontSize: 18)),
              ),
            if (passed)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => SystemNavigator.pop(),
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Çıkış Yap', style: TextStyle(fontSize: 18)),
              )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3E5F5), // Soft mor arka plan
        appBar: AppBar(
          title: const Text('Soruları Yanıtla 🧠', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFFAB47BC),
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          elevation: 0,
          centerTitle: true,
        ),
        body: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFFAB47BC)),
                    const SizedBox(height: 20),
                    Text(
                      'Yapay Zeka soruları hazırlıyor... 🤖',
                      style: TextStyle(fontSize: 20, color: Colors.purple.shade700, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              )
            : _questions.isEmpty
                ? const Center(child: Text('Soru üretilemedi.', style: TextStyle(fontSize: 20)))
                : _buildQuizBody(),
      ),
    );
  }

  Widget _buildQuizBody() {
    final question = _questions[_currentQuestionIndex];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // İlerleme Noktaları (Dots)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_questions.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index <= _currentQuestionIndex ? const Color(0xFFAB47BC) : Colors.grey.shade300,
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            
            // Soru Kartı
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Text(
                question.text,
                style: const TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A148C),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            
            // Şıklar
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  Color buttonColor = Colors.white;
                  Color textColor = Colors.black87;
                  IconData? resultIcon;

                  if (_isLastAnswerCorrect != null) {
                    if (index == question.correctOptionIndex) {
                      buttonColor = const Color(0xFF81C784); // Doğru (Yeşil)
                      textColor = Colors.white;
                      resultIcon = Icons.check_circle;
                    } else if (index != question.correctOptionIndex && _isLastAnswerCorrect == false) {
                      buttonColor = const Color(0xFFE57373); // Yanlış (Kırmızı)
                      textColor = Colors.white;
                      resultIcon = Icons.cancel;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 3,
                        ),
                        onPressed: _isLastAnswerCorrect == null 
                          ? () => _answerQuestion(index) 
                          : null,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                question.options[index],
                                style: TextStyle(fontSize: 20, color: textColor, fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (resultIcon != null && (_isLastAnswerCorrect == true ? index == question.correctOptionIndex : true))
                              Icon(resultIcon, color: Colors.white, size: 28),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
