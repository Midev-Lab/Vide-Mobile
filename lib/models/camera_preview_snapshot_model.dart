enum CameraPreviewState {
  unavailable,
  needsPermission,
  initializing,
  ready,
  error,
}

class CameraPreviewSnapshotModel {
  const CameraPreviewSnapshotModel({
    required this.state,
    this.permissionPermanentlyDenied = false,
    this.errorMessage,
  });

  final CameraPreviewState state;
  final bool permissionPermanentlyDenied;
  final String? errorMessage;
}
