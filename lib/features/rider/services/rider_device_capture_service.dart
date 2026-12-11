import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/rider_models.dart';

/// Typed failure thrown when camera, gallery, or GPS capture fails.
class RiderCaptureException implements Exception {
  const RiderCaptureException(
    this.message, {
    this.isPermissionDenied = false,
    this.isPermanentlyDenied = false,
  });

  final String message;
  final bool isPermissionDenied;
  final bool isPermanentlyDenied;

  @override
  String toString() => message;
}

/// Abstracts device camera, gallery, file-reading, and GPS capture for testability.
abstract class RiderDeviceCaptureService {
  Future<RiderPickedPhotoProof?> pickPhoto({required bool fromCamera});

  Future<Uint8List> readPhotoBytes(String localFilePath);

  Future<RiderCapturedGpsProof> captureGpsLocation();
}

/// Default production implementation using `image_picker`, `permission_handler`,
/// and the native `rider_location` MethodChannel on Android.
class PlatformRiderDeviceCaptureService implements RiderDeviceCaptureService {
  PlatformRiderDeviceCaptureService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  static const MethodChannel _locationChannel = MethodChannel(
    'com.worlidairy.worli_dairy_app/rider_location',
  );

  final ImagePicker _imagePicker;

  @override
  Future<RiderPickedPhotoProof?> pickPhoto({required bool fromCamera}) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) return null;

      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        throw const RiderCaptureException(
          'Captured image file was empty. Please retake or pick another photo.',
        );
      }

      final name = picked.name.isNotEmpty ? picked.name : 'proof.jpg';
      final lower = name.toLowerCase();
      final mimeType = lower.endsWith('.png')
          ? 'image/png'
          : (lower.endsWith('.webp') ? 'image/webp' : 'image/jpeg');

      return RiderPickedPhotoProof(
        localFilePath: picked.path,
        fileName: name,
        bytes: bytes,
        mimeType: mimeType,
        sourceLabel: fromCamera ? 'Camera Photo' : 'Gallery Photo',
      );
    } on RiderCaptureException {
      rethrow;
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('denied') || code.contains('permission')) {
        throw RiderCaptureException(
          fromCamera
              ? 'Camera access was denied. Please grant permission or switch to GPS proof.'
              : 'Photo gallery access was denied. Please grant permission or switch to GPS proof.',
          isPermissionDenied: true,
        );
      }
      throw RiderCaptureException(
        e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : 'Unable to access ${fromCamera ? 'camera' : 'gallery'} right now.',
      );
    } catch (e) {
      throw RiderCaptureException(
        'Unable to capture photo (${fromCamera ? 'camera' : 'gallery'}): $e',
      );
    }
  }

  @override
  Future<Uint8List> readPhotoBytes(String localFilePath) async {
    final file = XFile(localFilePath);
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const RiderCaptureException(
        'Saved local proof photo could not be read for upload.',
      );
    }
    return bytes;
  }

  @override
  Future<RiderCapturedGpsProof> captureGpsLocation() async {
    if (kIsWeb) {
      throw const RiderCaptureException(
        'GPS capture channel is unavailable on web. Use Photo Proof instead.',
      );
    }

    try {
      final permission = await Permission.locationWhenInUse.request();
      if (permission.isPermanentlyDenied) {
        throw const RiderCaptureException(
          'Location permission is permanently denied. Enable Location in app settings or use Photo Proof.',
          isPermissionDenied: true,
          isPermanentlyDenied: true,
        );
      }
      if (!permission.isGranted && !permission.isLimited) {
        throw const RiderCaptureException(
          'Location permission denied. Allow Location access or use Photo Proof.',
          isPermissionDenied: true,
        );
      }

      final result = await _locationChannel.invokeMapMethod<String, dynamic>(
        'getCurrentLocation',
      );
      if (result == null) {
        throw const RiderCaptureException(
          'Device location is currently unavailable. Ensure GPS is turned on and retry.',
        );
      }

      final lat = (result['latitude'] as num?)?.toDouble();
      final lng = (result['longitude'] as num?)?.toDouble();
      final accuracy = (result['accuracy'] as num?)?.toDouble();
      final timestampMs = (result['timestampMs'] as num?)?.toInt();

      if (lat == null || lng == null) {
        throw const RiderCaptureException(
          'Device returned incomplete GPS coordinates. Please retry.',
        );
      }

      return RiderCapturedGpsProof(
        latitude: lat,
        longitude: lng,
        accuracyMeters: accuracy,
        capturedAtUtc: timestampMs != null
            ? DateTime.fromMillisecondsSinceEpoch(timestampMs, isUtc: true)
            : DateTime.now().toUtc(),
      );
    } on RiderCaptureException {
      rethrow;
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('denied') || code.contains('permission')) {
        throw RiderCaptureException(
          e.message?.trim().isNotEmpty == true
              ? e.message!.trim()
              : 'Location permission denied.',
          isPermissionDenied: true,
        );
      }
      throw RiderCaptureException(
        e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : 'Unable to capture GPS location. Ensure GPS/Location is enabled.',
      );
    } catch (e) {
      throw RiderCaptureException('Unable to capture GPS location: $e');
    }
  }
}

class RiderDeviceCaptureResolver {
  const RiderDeviceCaptureResolver._();

  static RiderDeviceCaptureService resolve() {
    if (Get.isRegistered<RiderDeviceCaptureService>()) {
      return Get.find<RiderDeviceCaptureService>();
    }
    return Get.put<RiderDeviceCaptureService>(
      PlatformRiderDeviceCaptureService(),
      permanent: true,
    );
  }
}
