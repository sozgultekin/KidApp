import 'dart:io';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:image/image.dart' as img;

class DetectedPerson {
  final int id;
  final File faceThumbnail;
  final List<AssetEntity> photosOfPerson;
  bool isSelected;

  DetectedPerson({
    required this.id,
    required this.faceThumbnail,
    required this.photosOfPerson,
    this.isSelected = false,
  });
}

class FaceDetectionService {
  final faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: false,
      enableLandmarks: false,
      enableClassification: false,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  Future<List<DetectedPerson>> processPhotos(List<AssetEntity> photos) async {
    // This is a naive simulation of clustering for prototype purposes.
    // In a real app, we would use embeddings (e.g. FaceNet) to compare faces.
    // Here we will just detect faces, and group them very simply or just show them.
    
    List<DetectedPerson> detectedPersons = [];
    int personIdCounter = 1;

    for (var asset in photos) {
      final file = await asset.file;
      if (file == null) continue;

      final inputImage = InputImage.fromFile(file);
      final List<Face> faces = await faceDetector.processImage(inputImage);

      if (faces.isNotEmpty) {
        // Crop the first face to use as a thumbnail
        final face = faces.first;
        final rect = face.boundingBox;
        
        // We do naive matching (e.g., if we haven't found many people, add as new)
        // For prototype: we just group all photos containing ANY face under a "Person X" 
        // to simulate the UI, OR we extract the face image.
        
        // Let's extract the face thumbnail for UI
        File? thumbnail = await _cropFace(file, rect);
        if (thumbnail != null) {
           // check if we can simulate matching. For now, every face is a new person
           // unless we limit it. Let's limit to max 5 people for demo.
           if (detectedPersons.length < 5) {
             detectedPersons.add(
               DetectedPerson(
                 id: personIdCounter++,
                 faceThumbnail: thumbnail,
                 photosOfPerson: [asset], // Add this photo
               )
             );
           } else {
             // Add photo to random existing person to simulate clustering
             detectedPersons[personIdCounter % detectedPersons.length].photosOfPerson.add(asset);
           }
        }
      }
    }

    return detectedPersons;
  }

  Future<File?> _cropFace(File imageFile, Rect boundingBox) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(bytes);
      
      if (originalImage != null) {
        final x = boundingBox.left.toInt().clamp(0, originalImage.width);
        final y = boundingBox.top.toInt().clamp(0, originalImage.height);
        final w = boundingBox.width.toInt().clamp(0, originalImage.width - x);
        final h = boundingBox.height.toInt().clamp(0, originalImage.height - y);

        final faceImage = img.copyCrop(originalImage, x: x, y: y, width: w, height: h);
        
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/face_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await tempFile.writeAsBytes(img.encodeJpg(faceImage));
        return tempFile;
      }
    } catch (e) {
      print("Error cropping face: \$e");
    }
    return null;
  }
}
