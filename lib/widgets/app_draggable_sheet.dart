import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:vide/theme.dart';

typedef AppSheetBodyBuilder = Widget Function(
  BuildContext context,
  ScrollController scrollController,
);

typedef AppSheetOverlayBuilder = Widget Function(
  BuildContext context,
  ScrollController scrollController,
);

double calculateAppSheetDragSize({
  required double dragStartSize,
  required double verticalDelta,
  required double viewportHeight,
  required double minSize,
  required double maxSize,
}) {
  if (viewportHeight <= 0) return dragStartSize.clamp(minSize, maxSize);
  return (dragStartSize - verticalDelta / viewportHeight)
      .clamp(minSize, maxSize)
      .toDouble();
}

double calculateAppSheetSnapSize({
  required double currentSize,
  required List<double> snapSizes,
}) {
  if (snapSizes.isEmpty) return currentSize;
  var target = snapSizes.first;
  for (final candidate in snapSizes) {
    if ((candidate - currentSize).abs() < (target - currentSize).abs()) {
      target = candidate;
    }
  }
  return target;
}

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required Widget header,
  required AppSheetBodyBuilder bodyBuilder,
  double initialSize = 0.5,
  double maxSize = 0.92,
  double minSize = 0.25,
  List<double>? snapSizes,
  DraggableScrollableController? sheetController,
  AppSheetOverlayBuilder? bodyOverlayBuilder,
  EdgeInsets? bodyPadding,
  Color? barrierColor,
  bool isDismissible = true,
}) {
  final colors = AppColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    isDismissible: isDismissible,
    enableDrag: false,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: barrierColor ?? colors.scrim,
    clipBehavior: Clip.none,
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.sheetOpenDuration,
      reverseDuration: AppMotion.sheetCloseDuration,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
    builder: (context) => AppDraggableSheet(
      header: header,
      bodyBuilder: bodyBuilder,
      bodyOverlayBuilder: bodyOverlayBuilder,
      bodyPadding: bodyPadding,
      initialSize: initialSize,
      maxSize: maxSize,
      minSize: minSize,
      snapSizes: snapSizes,
      sheetController: sheetController,
    ),
  );
}

class AppDraggableSheet extends StatefulWidget {
  const AppDraggableSheet({
    super.key,
    required this.header,
    required this.bodyBuilder,
    this.bodyOverlayBuilder,
    this.bodyPadding,
    this.initialSize = 0.5,
    this.maxSize = 0.92,
    this.minSize = 0.25,
    this.snapSizes,
    this.sheetController,
  });

  final Widget header;
  final AppSheetBodyBuilder bodyBuilder;
  final AppSheetOverlayBuilder? bodyOverlayBuilder;
  final EdgeInsets? bodyPadding;
  final double initialSize;
  final double maxSize;
  final double minSize;
  final List<double>? snapSizes;
  final DraggableScrollableController? sheetController;

  @override
  State<AppDraggableSheet> createState() => _AppDraggableSheetState();
}

class _AppDraggableSheetState extends State<AppDraggableSheet> {
  late final DraggableScrollableController _sheetController;
  late final bool _ownsController;
  bool _didRequestDismiss = false;

  List<double> get _snapTargets =>
      widget.snapSizes ?? [widget.initialSize, widget.maxSize];

  double get _currentSize =>
      _sheetController.isAttached ? _sheetController.size : widget.initialSize;

  @override
  void initState() {
    super.initState();
    _sheetController =
        widget.sheetController ?? DraggableScrollableController();
    _ownsController = widget.sheetController == null;
  }

  @override
  void dispose() {
    if (_ownsController) _sheetController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_didRequestDismiss || !Navigator.canPop(context)) return;
    _didRequestDismiss = true;
    Navigator.of(context).pop();
  }

  bool _handleExtentChange(DraggableScrollableNotification notification) {
    if (notification.extent != notification.minExtent) return true;
    _dismiss();
    return true;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_sheetController.isAttached) return;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final next = calculateAppSheetDragSize(
      dragStartSize: _currentSize,
      verticalDelta: details.delta.dy,
      viewportHeight: viewportHeight,
      minSize: widget.minSize,
      maxSize: widget.maxSize,
    );
    _sheetController.jumpTo(next);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_sheetController.isAttached) return;
    final targets = _snapTargets;
    final firstTarget = targets.reduce(math.min);
    final dismissThreshold = (widget.minSize + firstTarget) / 2;
    if (_currentSize <= dismissThreshold) {
      _dismiss();
      return;
    }

    final target = calculateAppSheetSnapSize(
      currentSize: _currentSize,
      snapSizes: targets,
    );
    unawaited(
      _sheetController.animateTo(
        target,
        duration: AppMotion.sheetOpenDuration,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: NotificationListener<DraggableScrollableNotification>(
        onNotification: _handleExtentChange,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: widget.initialSize,
          minChildSize: widget.minSize,
          maxChildSize: widget.maxSize,
          snap: true,
          snapSizes: widget.snapSizes ?? [widget.initialSize, widget.maxSize],
          snapAnimationDuration: AppMotion.sheetOpenDuration,
          shouldCloseOnMinExtent: false,
          controller: _sheetController,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: AppRadii.sheetsTopMedium,
                boxShadow: AppShadows.sheetTop,
              ),
              child: ClipRRect(
                borderRadius: AppRadii.sheetsTopMedium,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragUpdate: _handleDragUpdate,
                      onVerticalDragEnd: _handleDragEnd,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSpacing.space8),
                          Center(
                            child: Container(
                              key: const Key('app-sheet-handle'),
                              width: AppSizes.sheetHandleWidth,
                              height: AppSizes.sheetHandleHeight,
                              decoration: BoxDecoration(
                                color: colors.gray.withValues(
                                  alpha: AppOpacity.subtle,
                                ),
                                borderRadius: AppRadii.pill,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space8),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space20,
                            ),
                            child: widget.header,
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: SingleChildScrollView(
                              controller: scrollController,
                              padding:
                                  widget.bodyPadding ??
                                  EdgeInsets.fromLTRB(
                                    AppSpacing.space20,
                                    AppSpacing.space8,
                                    AppSpacing.space20,
                                    AppSpacing.space16 + bottomInset,
                                  ),
                              child: widget.bodyBuilder(
                                context,
                                scrollController,
                              ),
                            ),
                          ),
                          if (widget.bodyOverlayBuilder != null)
                            widget.bodyOverlayBuilder!(
                              context,
                              scrollController,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
