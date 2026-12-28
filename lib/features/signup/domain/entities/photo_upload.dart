/// A photo that was taken since the screen opened.
class PhotoUpload {
  const PhotoUpload({this.filePath, this.progress, this.error});

  /// On the device. Null when the camera did not open.
  final String? filePath;

  /// From 0 to 1 while it is being uploaded.
  final double? progress;

  /// Why the camera or the upload failed.
  final String? error;

  bool get isUploading => progress != null;
}
