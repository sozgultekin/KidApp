import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/photobook_provider.dart';
import 'face_selection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  Future<void> _selectDateRange(BuildContext context) async {
    final provider = Provider.of<PhotobookProvider>(context, listen: false);
    
    final initialDateRange = DateTimeRange(
      start: provider.getStartDate ?? DateTime.now().subtract(const Duration(days: 30)),
      end: provider.getEndDate ?? DateTime.now(),
    );

    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: initialDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor, // Red
              onPrimary: Colors.white,
              onSurface: Colors.black, // Text color
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      provider.setDateRange(pickedRange.start, pickedRange.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ekin Smart City Photobook',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Consumer<PhotobookProvider>(
          builder: (context, provider, child) {
            String dateText = 'Tarih Aralığı Seçilmedi';
            if (provider.getStartDate != null && provider.getEndDate != null) {
              dateText = '${DateFormat('dd.MM.yyyy').format(provider.getStartDate!)} - ${DateFormat('dd.MM.yyyy').format(provider.getEndDate!)}';
            }

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.photo_album,
                  size: 100,
                  color: Color(0xFFE30613),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Unutulmaz Anılarınızı Kitaplaştırın',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Galerinizdeki fotoğrafları seçtiğiniz tarih aralığına göre tarayalım ve istediğiniz kişilerle harika bir fotokitap oluşturalım.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 48),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Seçilen Tarih',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dateText,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => _selectDateRange(context),
                        icon: const Icon(Icons.date_range),
                        label: const Text('Tarih Aralığı Seç'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE30613),
                          side: const BorderSide(color: Color(0xFFE30613)),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: (provider.getStartDate == null)
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FaceSelectionScreen(),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Fotoğrafları Tara ve Yüzleri Bul',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
