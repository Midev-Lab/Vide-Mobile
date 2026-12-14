import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:vide/models/photo_library_access_model.dart';
import 'package:vide/models/recent_photo_model.dart';

abstract interface class RecentPhotosService {
  Future<PhotoLibraryAccessModel> checkAccess();

  Future<PhotoLibraryAccessModel> requestAccess();

  Future<List<RecentPhotoModel>> loadRecent({required int limit});

  Future<void> openSettings();
}

class PhotoManagerRecentPhotosService implements RecentPhotosService {
  const PhotoManagerRecentPhotosService();

  @override
  Future<PhotoLibraryAccessModel> checkAccess() async {
    final permission = await PhotoManager.getPermissionState(
      requestOption: const PermissionRequestOption(),
    );
    return _accessFor(permission);
  }

  @override
  Future<PhotoLibraryAccessModel> requestAccess() async {
    final permission = await PhotoManager.requestPermissionExtend();
    return _accessFor(permission);
  }

  PhotoLibraryAccessModel _accessFor(PermissionState permission) {
    return PhotoLibraryAccessModel(
      isGranted: permission == PermissionState.authorized,
      requiresSettings:
          permission == PermissionState.denied ||
          permission == PermissionState.restricted,
    );
  }

  @override
  Future<List<RecentPhotoModel>> loadRecent({required int limit}) async {
    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      ),
    );
    if (albums.isEmpty) return const [];

    final assets = await albums.first.getAssetListRange(start: 0, end: limit);
    return assets
        .map(
          (asset) => RecentPhotoModel(
            id: asset.id,
            loadThumbnail: () => asset.thumbnailDataWithSize(
              const ThumbnailSize(152, 152),
              quality: 80,
            ),
            loadFile: () async {
              final file = await asset.file;
              return file == null ? null : XFile(file.path);
            },
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> openSettings() => PhotoManager.openSetting();
}

final recentPhotosServiceProvider = Provider<RecentPhotosService>(
  (ref) => const PhotoManagerRecentPhotosService(),
);
