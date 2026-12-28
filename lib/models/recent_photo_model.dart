import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';

class RecentPhotoModel {
  const RecentPhotoModel({
    required this.id,
    required this.loadThumbnail,
    required this.loadFile,
  });

  final String id;
  final Future<Uint8List?> Function() loadThumbnail;
  final Future<XFile?> Function() loadFile;
}
