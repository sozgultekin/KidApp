import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/photobook_provider.dart';
import '../services/gallery_service.dart';
import '../services/face_detection_service.dart';
import 'book_preview_screen.dart';

class FaceSelectionScreen extends StatefulWidget {
  const FaceSelectionScreen({Key? key}) : super(key: key);

  @override
  _FaceSelectionScreenState createState() => _FaceSelectionScreenState();
}

class _FaceSelectionScreenState extends State<FaceSelectionScreen> {
  bool _isProcessing = true;
  List<DetectedPerson> _persons = [];
  int _totalPhotosScanned = 0;

  @override
  void initState() {
    super.initState();
    _processPhotos();
  }

  Future<void> _processPhotos() async {
    final provider = Provider.of<PhotobookProvider>(context, listen: false);
    if (provider.getStartDate == null || provider.getEndDate == null) return;

    final galleryService = GalleryService();
    final photos = await galleryService.getPhotosInRange(provider.getStartDate!, provider.getEndDate!);
    
    setState(() {
      _totalPhotosScanned = photos.length;
    });

    final faceService = FaceDetectionService();
    // In prototype, limit processing to first 50 photos so it doesn't take forever
    final photosToProcess = photos.length > 50 ? photos.sublist(0, 50) : photos;
    final persons = await faceService.processPhotos(photosToProcess);

    setState(() {
      _persons = persons;
      _isProcessing = false;
    });
  }

  void _generateBook() {
    // Collect all selected photos
    final List<dynamic> finalPhotos = [];
    for (var person in _persons) {
      if (person.isSelected) {
        finalPhotos.addAll(person.photosOfPerson);
      }
    }
    
    // Remove duplicates
    final uniquePhotos = finalPhotos.toSet().toList();

    if (uniquePhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen en az bir kişi seçin veya seçilen kişilerde fotoğraf bulunamadı.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookPreviewScreen(photos: uniquePhotos.cast()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kişileri Seçin'),
      ),
      body: _isProcessing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFE30613)),
                  const SizedBox(height: 24),
                  Text('Taranan Fotoğraf: $_totalPhotosScanned'),
                  const SizedBox(height: 8),
                  const Text('Yüzler analiz ediliyor, lütfen bekleyin...'),
                ],
              ),
            )
          : _persons.isEmpty
              ? const Center(child: Text('Bu tarihler arasında yüz bulunamadı.'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Kitapta yer almasını istediğiniz kişileri seçin:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: _persons.length,
                          itemBuilder: (context, index) {
                            final person = _persons[index];
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  person.isSelected = !person.isSelected;
                                });
                              },
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: person.isSelected ? const Color(0xFFE30613) : Colors.transparent,
                                          width: 4,
                                        ),
                                        image: DecorationImage(
                                          image: FileImage(person.faceThumbnail),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      child: person.isSelected
                                          ? const Align(
                                              alignment: Alignment.bottomRight,
                                              child: CircleAvatar(
                                                radius: 12,
                                                backgroundColor: Color(0xFFE30613),
                                                child: Icon(Icons.check, size: 16, color: Colors.white),
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${person.photosOfPerson.length} Fotoğraf',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _generateBook,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: const Text('Fotokitap Oluştur'),
                      ),
                    ],
                  ),
                ),
    );
  }
}
