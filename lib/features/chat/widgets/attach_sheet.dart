import 'dart:async';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/app/routes.dart';
import '../../../core/theme/theme.dart';
import 'package:vide/features/chat/state/chat_quota_providers.dart';
import '../../../shared/widgets/app_draggable_sheet.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_pressable.dart';
import 'package:vide/features/chat/data/models/attach_action.dart';
import 'package:vide/features/chat/data/services/attach_picker_service.dart';
import 'package:vide/features/chat/data/services/camera_preview_controller.dart';
import 'package:vide/features/chat/data/services/recent_photos_service.dart';
import 'package:vide/features/chat/state/attach_sheet_controller.dart';
import 'package:vide/features/chat/widgets/add_chat_card.dart';
import 'package:vide/features/chat/widgets/recent_photos_strip.dart';
import 'package:vide/features/chat/widgets/scan_tile.dart';
import 'package:vide/features/chat/widgets/utility_tile.dart';

const _attachSheetMaxExtent = 0.85;
const _attachSheetMinExtent = 0.25;
const _attachSheetMinSize = 0.3;
const _attachSheetMaxSize = 0.6;

double _styleLineHeight(TextStyle style) =>
    (style.height ?? 1) * (style.fontSize ?? 14);

Future<int?> showAttachSheet({
  required BuildContext context,
  VoidCallback? onCameraPicked,
  VoidCallback? onPhotosPicked,
  VoidCallback? onFilesPicked,
  VoidCallback? onAddChat,
  VoidCallback? onLimitReached,
  ValueChanged<XFile>? onPhotoPicked,
  ValueChanged<XFile>? onRecentPhotoPicked,
  ValueChanged<XFile>? onFilePicked,
}) {
  HapticFeedback.lightImpact();

  final colors = AppColors.of(context);
  final media = MediaQuery.of(context);
  final bottomInset = media.viewPadding.bottom;
  final headerHeight =
      AppSpacing.space8 +
      AppSizes.sheetHandleHeight +
      AppSpacing.space8 +
      _styleLineHeight(AppTextStyles.attachSheetTitle) +
      AppSpacing.attachSheetTitleGap +
      _styleLineHeight(AppTextStyles.attachSheetHeaderSubtitle);
  final initialPixels =
      headerHeight +
      AppSpacing.attachSheetHeaderToContent +
      AppSpacing.attachSheetActionHeight +
      AppSizes.attachSheetBentoGap +
      AppSizes.attachSheetAddChatHeight +
      AppSpacing.attachSheetBentoToRecent +
      _styleLineHeight(AppTextStyles.attachSheetSectionLabel) +
      bottomInset +
      AppSpacing.attachSheetBottomPadding;
  final initialSize = (initialPixels / media.size.height)
      .clamp(_attachSheetMinSize, _attachSheetMaxSize)
      .toDouble();

  return showAppSheet<int>(
    context: context,
    initialSize: initialSize,
    maxSize: _attachSheetMaxExtent,
    minSize: _attachSheetMinExtent,
    snapSizes: [initialSize, _attachSheetMaxExtent],
    bodyPadding: EdgeInsets.fromLTRB(
      0,
      AppSpacing.attachSheetHeaderToContent,
      0,
      bottomInset + AppSpacing.attachSheetBottomPadding,
    ),
    barrierColor: colors.scrim.withValues(alpha: AppOpacity.attachSheetScrim),
    header: _SheetHeader(onClose: () => Navigator.of(context).pop()),
    bodyBuilder: (context, scrollController) => _AttachSheetContent(
      onCameraPicked: onCameraPicked,
      onPhotosPicked: onPhotosPicked,
      onFilesPicked: onFilesPicked,
      onAddChat: onAddChat,
      onLimitReached: onLimitReached,
      onPhotoPicked: onPhotoPicked,
      onRecentPhotoPicked: onRecentPhotoPicked,
      onFilePicked: onFilePicked,
    ),
  );
}

class _AttachSheetContent extends ConsumerStatefulWidget {
  const _AttachSheetContent({
    this.onCameraPicked,
    this.onPhotosPicked,
    this.onFilesPicked,
    this.onAddChat,
    this.onLimitReached,
    this.onPhotoPicked,
    this.onRecentPhotoPicked,
    this.onFilePicked,
  });

  final VoidCallback? onCameraPicked;
  final VoidCallback? onPhotosPicked;
  final VoidCallback? onFilesPicked;
  final VoidCallback? onAddChat;
  final VoidCallback? onLimitReached;
  final ValueChanged<XFile>? onPhotoPicked;
  final ValueChanged<XFile>? onRecentPhotoPicked;
  final ValueChanged<XFile>? onFilePicked;

  @override
  ConsumerState<_AttachSheetContent> createState() =>
      _AttachSheetContentState();
}

class _AttachSheetContentState extends ConsumerState<_AttachSheetContent>
    with WidgetsBindingObserver {
  late final AttachSheetController _controller;
  Animation<double>? _routeAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AttachSheetController(
      cameraController: ref.read(cameraPreviewControllerFactoryProvider)(),
      recentPhotosService: ref.read(recentPhotosServiceProvider),
      pickerService: ref.read(attachPickerServiceProvider),
    )..addListener(_handleControllerChanged);
    _controller.initializePhotos();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (identical(animation, _routeAnimation)) return;
    _routeAnimation?.removeStatusListener(_handleRouteStatus);
    _routeAnimation = animation;
    _routeAnimation?.addStatusListener(_handleRouteStatus);
    if (animation?.status == AnimationStatus.completed) {
      _prepareCameraAfterOpen();
    }
  }

  void _handleRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _prepareCameraAfterOpen();
  }

  void _prepareCameraAfterOpen() {
    _controller.prepareCameraAfterOpen();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.handleLifecycle(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _routeAnimation?.removeStatusListener(_handleRouteStatus);
    _controller.removeListener(_handleControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _reportPhotoError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'attach sheet photo library',
      ),
    );
  }

  Future<void> _onRecentPhotoTap(RecentPhoto photo) async {
    try {
      final file = await _controller.loadPhotoFile(photo);
      if (!mounted) return;
      if (file == null) {
        _showMessage('This photo is no longer available.');
        return;
      }
      Navigator.of(context).pop(1);
      widget.onRecentPhotoPicked?.call(file);
    } on PlatformException catch (error, stackTrace) {
      _reportPhotoError(error, stackTrace);
      if (mounted) _showMessage('Could not open this photo. Try another.');
    } on FileSystemException catch (error, stackTrace) {
      _reportPhotoError(error, stackTrace);
      if (mounted) _showMessage('Could not open this photo. Try another.');
    }
  }

  Future<void> _pickGalleryPhoto() async {
    XFile? photo;
    try {
      photo = await _controller.pickGalleryPhoto();
    } on PlatformException catch (error, stackTrace) {
      _reportPhotoError(error, stackTrace);
      if (mounted) _showMessage('Could not open the photo library.');
      return;
    }
    if (photo == null || !mounted) return;
    Navigator.of(context).pop(1);
    widget.onPhotosPicked?.call();
    widget.onPhotoPicked?.call(photo);
  }

  Future<void> _pickFile() async {
    XFile? file;
    try {
      file = await _controller.pickFile();
    } on PlatformException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'attach sheet file picker',
        ),
      );
      if (mounted) _showMessage('Could not open the file picker.');
      return;
    }
    if (file == null || !mounted) return;
    Navigator.of(context).pop(2);
    widget.onFilesPicked?.call();
    widget.onFilePicked?.call(file);
  }

  Future<void> _scanNotes() async {
    var status = _controller.cameraController.status.value;
    if (status.state == CameraPreviewState.needsPermission) {
      if (status.permissionPermanentlyDenied) {
        await _showCameraSettingsDialog();
        return;
      }
      await _controller.cameraController.checkPermissionAndInitialize(
        requestPermission: true,
      );
      if (!mounted) return;
      status = _controller.cameraController.status.value;
      if (status.state == CameraPreviewState.needsPermission) {
        if (status.permissionPermanentlyDenied) {
          await _showCameraSettingsDialog();
        } else {
          _showMessage('Camera access was not granted.');
        }
        return;
      }
    }

    if (status.state == CameraPreviewState.ready) {
      await _openScanner();
      return;
    }
    if (status.state == CameraPreviewState.initializing) return;
    _showMessage(
      status.errorMessage ?? 'Camera is unavailable on this device.',
    );
  }

  Future<void> _showCameraSettingsDialog() async {
    final colors = AppColors.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cards),
        title: Text(
          'Camera access is off',
          style: AppTextStyles.attachSheetTitle.copyWith(color: colors.green),
        ),
        content: Text(
          'Allow camera access in settings to scan your notes.',
          style: AppTextStyles.uiBody.copyWith(color: colors.gray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              unawaited(_openCameraSettings());
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _openCameraSettings() async {
    try {
      await _controller.openCameraSettings();
    } on PlatformException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'attach sheet camera settings',
        ),
      );
      if (mounted) _showMessage('Could not open settings.');
    }
  }

  Future<void> _openScanner() async {
    final photo = await context.push<XFile?>(
      AppRoutes.scanner,
      extra: _controller.cameraController,
    );
    if (!mounted || photo == null) return;
    Navigator.of(context).pop(0);
    widget.onCameraPicked?.call();
    widget.onPhotoPicked?.call(photo);
  }

  void _showQuotaLimitMessage() {
    _showMessage("You've used your chats for today");
    widget.onLimitReached?.call();
  }

  void _showMessage(String message) {
    final colors = AppColors.of(context);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTextStyles.uiBody.copyWith(color: colors.card),
          ),
          backgroundColor: colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cards),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(chatQuotaProvider, (previous, next) {
      next.whenOrNull(
        error: (error, stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'chat quota',
            ),
          );
          if (mounted) _showMessage('Could not load chat availability.');
        },
      );
    });
    final quota = ref.watch(chatQuotaProvider).valueOrNull;
    final actions = <AttachAction>[
      AttachAction(
        id: 'scan-notes',
        label: 'Scan notes',
        subtitle: 'Use your camera',
        icon: AppIcons.camera,
        kind: AttachActionKind.hero,
        onTap: _scanNotes,
      ),
      AttachAction(
        id: 'photos',
        label: 'Photos',
        icon: AppIcons.image,
        kind: AttachActionKind.utility,
        onTap: _pickGalleryPhoto,
      ),
      AttachAction(
        id: 'files',
        label: 'Files',
        icon: AppIcons.fileArrowUp,
        kind: AttachActionKind.utility,
        onTap: _pickFile,
      ),
    ];
    final heroAction = actions.firstWhere(
      (action) => action.kind == AttachActionKind.hero,
    );
    final utilityActions = actions
        .where((action) => action.kind != AttachActionKind.hero)
        .toList(growable: false);
    final showRecent =
        !_controller.isLoadingPhotos &&
        _controller.photoError == null &&
        _controller.photoAccess?.isGranted == true &&
        _controller.recentPhotos.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.attachSheetPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ActionBlock(
                heroAction: heroAction,
                utilityActions: utilityActions,
                cameraController: _controller.cameraController,
              ),
              const SizedBox(height: AppSizes.attachSheetBentoGap),
              AddChatCard(
                quota: quota,
                onAddChat: () {
                  Navigator.of(context).pop(3);
                  widget.onAddChat?.call();
                },
                onLimitReached: _showQuotaLimitMessage,
              ),
              if (showRecent) ...[
                const SizedBox(height: AppSpacing.attachSheetBentoToRecent),
                Text(
                  'Recent',
                  style: AppTextStyles.attachSheetSectionLabel.copyWith(
                    color: AppColors.of(context).gray,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showRecent) ...[
          const SizedBox(height: AppSpacing.attachSheetRecentLabelToStrip),
          RecentPhotosStrip(
            photos: _controller.recentPhotos,
            onPhotoTap: _onRecentPhotoTap,
          ),
        ],
      ],
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bring something in',
                style: AppTextStyles.attachSheetTitle.copyWith(
                  color: colors.green,
                ),
              ),
              const SizedBox(height: AppSpacing.attachSheetTitleGap),
              Text(
                'Notes, photos or a past chat',
                style: AppTextStyles.attachSheetHeaderSubtitle.copyWith(
                  color: colors.gray,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        _SheetCloseButton(onTap: onClose),
      ],
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: 'Close attach sheet',
      onTap: onTap,
      minimumWidth: AppSizes.attachSheetCloseButton,
      minimumHeight: AppSizes.attachSheetCloseButton,
      child: Container(
        width: AppSizes.attachSheetCloseButton,
        height: AppSizes.attachSheetCloseButton,
        decoration: BoxDecoration(color: colors.hover, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: AppIcon(
          AppIcons.x,
          size: AppSizes.iconMenu,
          color: colors.green,
        ),
      ),
    );
  }
}

class _ActionBlock extends StatelessWidget {
  const _ActionBlock({
    required this.heroAction,
    required this.utilityActions,
    required this.cameraController,
  });

  final AttachAction heroAction;
  final List<AttachAction> utilityActions;
  final CameraPreviewController cameraController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.attachSheetActionHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: ValueListenableBuilder<CameraPreviewSnapshot>(
              valueListenable: cameraController.status,
              builder: (context, snapshot, _) => ScanTile(
                snapshot: snapshot,
                cameraController: cameraController,
                onTap: heroAction.onTap,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.attachSheetBentoGap),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < utilityActions.length; index++) ...[
                  if (index > 0)
                    const SizedBox(height: AppSpacing.attachSheetUtilityGap),
                  SizedBox(
                    height: AppSpacing.attachSheetUtilityTileHeight,
                    child: UtilityTile(action: utilityActions[index]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
