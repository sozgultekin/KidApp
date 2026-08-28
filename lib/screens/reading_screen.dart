import 'package:flutter/material.dart';
import 'quiz_screen.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int _currentPage = 1;
  final int _targetPage = 10; // Bu değer ebeveyn panelinden gelecek

  // Sabit örnek metinler
  final List<String> _bookPages = [
    "Bir zamanlar ormanın derinliklerinde küçük bir tavşan yaşardı. Bu tavşanın adı Pamuk'tu.",
    "Pamuk her sabah erken kalkar, ormandaki en tatlı havuçları bulmak için yola çıkardı.",
    "Bir gün karşısına bilge bir baykuş çıktı. Baykuş ona 'Ormanın sırrını biliyor musun?' diye sordu.",
    "Pamuk merakla kulaklarını dikti. Ormanın sırrı ne olabilirdi ki?",
    "Baykuş, 'Sır, sadece paylaşmayı bilenlerin görebileceği sihirli bir göldür' dedi.",
    "Bunu duyan Pamuk hemen en yakın arkadaşı sincap ile havuçlarını paylaşmaya karar verdi.",
    "Sincap çok mutlu oldu ve Pamuk'a teşekkür etti.",
    "O anda ağaçların arasından parlayan mavi bir ışık belirdi.",
    "Bu sihirli gölün ışığıydı! Pamuk ve sincap göle doğru koştular.",
    "Gölün suyu o kadar berraktı ki, içindeki sihirli balıkları görebiliyorlardı. Pamuk ormanın sırrını öğrenmişti."
  ];

  void _nextPage() {
    if (_currentPage < _bookPages.length) {
      setState(() {
        _currentPage++;
      });
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
    }
  }

  void _attemptExit() {
    // Çıkış yapmak veya hedefe ulaşmak istendiğinde Sınav Ekranına yönlendir.
    // Okunan metinlerin tamamını birleştirip yapay zekaya göndereceğiz.
    String readText = _bookPages.sublist(0, _currentPage).join(" ");
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(readText: readText),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // PopScope ile Android geri tuşunu yakalayıp çıkışı engelliyoruz.
    // Kullanıcı geri tuşuna basarsa direkt _attemptExit() çalışır (Sınav moduna girer).
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _attemptExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Okuma Zamanı'),
          automaticallyImplyLeading: false, // Sol üstteki varsayılan geri tuşunu gizler
          actions: [
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              onPressed: _attemptExit,
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    _bookPages[_currentPage - 1],
                    style: const TextStyle(fontSize: 24, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: _currentPage > 1 ? _previousPage : null,
                    child: const Text('Önceki'),
                  ),
                  Text('Sayfa $_currentPage / ${_bookPages.length}'),
                  ElevatedButton(
                    onPressed: _currentPage < _bookPages.length ? _nextPage : null,
                    child: const Text('Sonraki'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_currentPage == _targetPage)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _attemptExit,
                  child: const Text('Hedefe Ulaştın! Sınava Geç'),
                )
            ],
          ),
        ),
      ),
    );
  }
}
