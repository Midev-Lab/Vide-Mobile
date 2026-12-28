import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/models/recent_photo_model.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/services/recent_photos_service.dart';

class RecentPhotosStrip extends StatelessWidget {
  const RecentPhotosStrip({
    super.key,
    required this.photos,
    required this.onPhotoTap,
  });

  final List<RecentPhotoModel> photos;
  final ValueChanged<RecentPhotoModel> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.attachSheetThumbnail,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: AppSpacing.attachSheetPadding),
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: AppSpacing.attachSheetThumbnailGap),
        itemBuilder: (context, index) => _RecentPhotoThumbnail(
          photo: photos[index],
          index: index,
          onTap: () => onPhotoTap(photos[index]),
        ),
      ),
    );
  }
}

class _RecentPhotoThumbnail extends StatefulWidget {
  const _RecentPhotoThumbnail({
    required this.photo,
    required this.index,
    required this.onTap,
  });

  final RecentPhotoModel photo;
  final int index;
  final VoidCallback onTap;

  @override
  State<_RecentPhotoThumbnail> createState() => _RecentPhotoThumbnailState();
}

class _RecentPhotoThumbnailState extends State<_RecentPhotoThumbnail> {
  late Future<Uint8List?> _thumbnail;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  @override
  void didUpdateWidget(covariant _RecentPhotoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.id != widget.photo.id) _loadThumbnail();
  }

  void _loadThumbnail() {
    _thumbnail = _load();
  }

  Future<Uint8List?> _load() async {
    try {
      return await widget.photo.loadThumbnail();
    } on PlatformException catch (error, stackTrace) {
      _reportThumbnailError(error, stackTrace);
      rethrow;
    } on FileSystemException catch (error, stackTrace) {
      _reportThumbnailError(error, stackTrace);
      rethrow;
    }
  }

  void _reportThumbnailError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'recent photo thumbnail',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: 'Recent photo ${widget.index + 1}, attach photo',
      onTap: widget.onTap,
      minimumWidth: AppSizes.attachSheetThumbnail,
      minimumHeight: AppSizes.attachSheetThumbnail,
      child: ClipRRect(
        borderRadius: AppRadii.attachSheetThumbnail,
        child: SizedBox(
          width: AppSizes.attachSheetThumbnail,
          height: AppSizes.attachSheetThumbnail,
          child: FutureBuilder<Uint8List?>(
            future: _thumbnail,
            builder: (context, snapshot) {
              final data = snapshot.data;
              if (data == null || snapshot.hasError) {
                return ColoredBox(color: colors.hover);
              }
              return TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: AppOpacity.transparent,
                  end: AppOpacity.opaque,
                ),
                duration: AppMotion.attachSheetPreviewFadeDuration,
                curve: Curves.easeOutCubic,
                builder: (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: Image.memory(
                  data,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
