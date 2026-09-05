import 'package:photo_manager/photo_manager.dart';

class GalleryService {
  Future<List<AssetEntity>> getPhotosInRange(DateTime start, DateTime end) async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (!ps.hasAccess) {
      return [];
    }

    // Get all albums (recent)
    final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
    );

    if (albums.isEmpty) return [];

    final AssetPathEntity recent = albums.first;
    final int assetCount = await recent.assetCountAsync;
    
    // For performance in prototype, we just fetch a bunch and filter. 
    // In production, we'd paginate or use FilterOptionGroup if supported natively.
    final List<AssetEntity> allAssets = await recent.getAssetListRange(start: 0, end: assetCount);
    
    // Filter by date
    final List<AssetEntity> filtered = allAssets.where((asset) {
      return asset.createDateTime.isAfter(start) && asset.createDateTime.isBefore(end.add(const Duration(days: 1)));
    }).toList();

    return filtered;
  }
}
