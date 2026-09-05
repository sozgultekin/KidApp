import 'package:flutter/material.dart';
import 'quiz_screen.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int _currentPage = 1;
  final int _targetPage = 10;

  final List<String> _bookPages = [
    "Bir zamanlar ormanın derinliklerinde küçük bir tavşan yaşardı. Bu tavşanın adı Pamuk'tu. 🐰",
    "Pamuk her sabah erken kalkar, ormandaki en tatlı havuçları bulmak için yola çıkardı. 🥕",
    "Bir gün karşısına bilge bir baykuş çıktı. Baykuş ona 'Ormanın sırrını biliyor musun?' diye sordu. 🦉",
    "Pamuk merakla kulaklarını dikti. Ormanın sırrı ne olabilirdi ki? ✨",
    "Baykuş, 'Sır, sadece paylaşmayı bilenlerin görebileceği sihirli bir göldür' dedi. 💧",
    "Bunu duyan Pamuk hemen en yakın arkadaşı sincap ile havuçlarını paylaşmaya karar verdi. 🐿️",
    "Sincap çok mutlu oldu ve Pamuk'a teşekkür etti. 🥰",
    "O anda ağaçların arasından parlayan mavi bir ışık belirdi. 🌟",
    "Bu sihirli gölün ışığıydı! Pamuk ve sincap göle doğru koştular. 🏃‍♂️",
    "Gölün suyu o kadar berraktı ki, içindeki sihirli balıkları görebiliyorlardı. Pamuk ormanın sırrını öğrenmişti. 🐟"
  ];

  void _nextPage() {
    if (_currentPage < _bookPages.length) {
      setState(() => _currentPage++);
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() => _currentPage--);
    }
  }

  void _attemptExit() {
    String readText = _bookPages.sublist(0, _currentPage).join(" ");
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => QuizScreen(readText: readText)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _attemptExit();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF9E6), // Göz yormayan krem rengi
        appBar: AppBar(
          title: const Text('Okuma Zamanı 📖', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF81C784), // Soft yeşil
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.exit_to_app, size: 28),
              onPressed: _attemptExit,
              tooltip: 'Çıkış / Sınav',
            )
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // İlerleme Çubuğu
                LinearProgressIndicator(
                  value: _currentPage / _bookPages.length,
                  backgroundColor: Colors.grey.shade300,
                  color: const Color(0xFF81C784),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 20),
                
                // Hikaye Kartı
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _bookPages[_currentPage - 1],
                        style: const TextStyle(
                          fontSize: 26,
                          height: 1.6,
                          color: Color(0xFF3E2723), // Koyu kahverengi
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Navigasyon Butonları
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavButton(
                      icon: Icons.arrow_back_ios_rounded,
                      text: 'Önceki',
                      onPressed: _currentPage > 1 ? _previousPage : null,
                      color: Colors.blue.shade300,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_currentPage / ${_bookPages.length}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    _buildNavButton(
                      icon: Icons.arrow_forward_ios_rounded,
                      text: 'Sonraki',
                      onPressed: _currentPage < _bookPages.length ? _nextPage : null,
                      color: Colors.blue.shade300,
                      isForward: true,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                
                // Hedef Butonu
                if (_currentPage == _targetPage)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 5,
                      ),
                      onPressed: _attemptExit,
                      icon: const Icon(Icons.star, size: 30),
                      label: const Text('Hedefe Ulaştın! Sınava Geç 🎉', style: TextStyle(fontSize: 22)),
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String text,
    required VoidCallback? onPressed,
    required Color color,
    bool isForward = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: onPressed == null ? 0 : 4,
      ),
      child: Row(
        children: [
          if (!isForward) Icon(icon, size: 20),
          if (!isForward) const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (isForward) const SizedBox(width: 8),
          if (isForward) Icon(icon, size: 20),
        ],
      ),
    );
  }
}
