import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// Takes photos with the phone's camera, already compressed. Documents and proofs
/// of work must be photographed on the spot, never taken from the gallery.
abstract interface class PhotoCamera {
  /// The path of a new photo on the device, or null when the user went back.
  Future<String?> take({bool isSelfie = false});

  /// The path of a photo from the gallery, or null when the user went back. Only
  /// for the proof of a transfer, which is a screenshot of this same phone.
  Future<String?> pick();

  /// The driver's own photo, which may come from the gallery. It is smaller, so
  /// it uploads fast on a weak network. Null when the user went back.
  Future<String?> takeProfilePhoto({required bool fromGallery});

  /// Android can close the app while the camera is open. This is the photo that
  /// was taken then, or null. Ask for it once when a photo screen opens.
  Future<String?> takeLost();
}

@LazySingleton(as: PhotoCamera)
class DevicePhotoCamera implements PhotoCamera {
  const DevicePhotoCamera(this._picker);

  /// Enough to read an ID card, in a few hundred kilobytes.
  static const double _maxSide = 1600;

  /// Of a profile photo, which is only shown small.
  static const double _maxProfileSide = 512;
  static const int _quality = 80;

  final ImagePicker _picker;

  @override
  Future<String?> take({bool isSelfie = false}) async {
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: isSelfie ? CameraDevice.front : CameraDevice.rear,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return photo?.path;
  }

  @override
  Future<String?> pick() async {
    final photo = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return photo?.path;
  }

  @override
  Future<String?> takeProfilePhoto({required bool fromGallery}) async {
    final photo = await _picker.pickImage(
      source: fromGallery ? ImageSource.gallery : ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: _maxProfileSide,
      maxHeight: _maxProfileSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return photo?.path;
  }

  @override
  Future<String?> takeLost() async {
    // Only Android has this call.
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    final lost = await _picker.retrieveLostData();
    return lost.files?.firstOrNull?.path;
  }
}
