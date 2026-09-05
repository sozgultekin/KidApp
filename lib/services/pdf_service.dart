import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';

class PdfService {
  Future<File?> generatePhotobook(List<AssetEntity> photos) async {
    final pdf = pw.Document();

    // Add Cover Page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'Ekin Smart City Technology',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#e30613')),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'Benim Fotokitabı',
                  style: pw.TextStyle(fontSize: 48, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  '${DateTime.now().year}',
                  style: const pw.TextStyle(fontSize: 24),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Add Photo Pages
    // For simplicity, we put 2 photos per page
    for (int i = 0; i < photos.length; i += 2) {
      final file1 = await photos[i].file;
      final file2 = (i + 1 < photos.length) ? await photos[i + 1].file : null;

      if (file1 == null) continue;
      
      final image1 = pw.MemoryImage(file1.readAsBytesSync());
      final image2 = file2 != null ? pw.MemoryImage(file2.readAsBytesSync()) : null;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    margin: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black, width: 2),
                    ),
                    child: pw.Image(image1, fit: pw.BoxFit.contain),
                  ),
                ),
                if (image2 != null)
                  pw.Expanded(
                    child: pw.Container(
                      margin: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.black, width: 2),
                      ),
                      child: pw.Image(image2, fit: pw.BoxFit.contain),
                    ),
                  ),
                if (image2 == null) pw.Expanded(child: pw.Container()),
              ],
            );
          },
        ),
      );
    }

    // Save to temp directory
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/fotokitap_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      print('Error saving PDF: \$e');
      return null;
    }
  }
}
