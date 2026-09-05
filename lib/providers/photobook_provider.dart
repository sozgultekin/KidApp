import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class PhotobookProvider extends ChangeNotifier {
  DateTime? startDate;
  DateTime? endDate;
  List<AssetEntity> _selectedPhotos = [];
  bool _isLoading = false;

  DateTime? get getStartDate => startDate;
  DateTime? get getEndDate => endDate;
  List<AssetEntity> get selectedPhotos => _selectedPhotos;
  bool get isLoading => _isLoading;

  void setDateRange(DateTime start, DateTime end) {
    startDate = start;
    endDate = end;
    notifyListeners();
  }

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void setPhotos(List<AssetEntity> photos) {
    _selectedPhotos = photos;
    notifyListeners();
  }
}
