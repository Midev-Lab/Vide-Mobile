class PhotoLibraryAccessModel {
  const PhotoLibraryAccessModel({
    required this.isGranted,
    required this.requiresSettings,
  });

  final bool isGranted;
  final bool requiresSettings;
}
