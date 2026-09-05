import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_service.dart';

class BookPreviewScreen extends StatefulWidget {
  final List<AssetEntity> photos;

  const BookPreviewScreen({Key? key, required this.photos}) : super(key: key);

  @override
  _BookPreviewScreenState createState() => _BookPreviewScreenState();
}

class _BookPreviewScreenState extends State<BookPreviewScreen> {
  bool _isGenerating = true;
  File? _pdfFile;

  @override
  void initState() {
    super.initState();
    _generatePdf();
  }

  Future<void> _generatePdf() async {
    final pdfService = PdfService();
    final file = await pdfService.generatePhotobook(widget.photos);
    
    setState(() {
      _pdfFile = file;
      _isGenerating = false;
    });
  }

  void _sharePdf() {
    if (_pdfFile != null) {
      Share.shareXFiles([XFile(_pdfFile!.path)], text: 'İşte Fotokitabım!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitap Önizlemesi'),
      ),
      body: _isGenerating
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFFE30613)),
                  SizedBox(height: 24),
                  Text('PDF Fotokitap oluşturuluyor...'),
                  SizedBox(height: 8),
                  Text('Bu işlem fotoğraf sayısına göre biraz sürebilir.'),
                ],
              ),
            )
          : _pdfFile == null
              ? const Center(child: Text('PDF oluşturulurken bir hata oluştu.'))
              : Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.picture_as_pdf, size: 100, color: Color(0xFFE30613)),
                      const SizedBox(height: 24),
                      const Text(
                        'Harika! Fotokitabınız Hazır.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Toplam ${widget.photos.length} fotoğraf ile kitabınız oluşturuldu.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 48),
                      ElevatedButton.icon(
                        onPressed: _sharePdf,
                        icon: const Icon(Icons.share),
                        label: const Text('PDF\'i Paylaş / Kaydet'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
