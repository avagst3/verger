import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class ImagePickerHelper {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImage(BuildContext context, ImageSource source) async {
    // 1. Check Permissions
    final hasPermission = await _handlePermission(source);

    if (!hasPermission) {
      _showPermissionDialog(context);
      return null;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);

      if (pickedFile != null) {
        return pickedFile.path;
      }
    } catch (e) {
      print("Error picking image: $e");
      return null;
    }
  }

  Future<bool> _handlePermission(ImageSource source) async {
    PermissionStatus status;

    if (source == ImageSource.camera) {
      // Camera always requires permission
      status = await Permission.camera.request();
    } else {
      // For Gallery:
      if (Platform.isAndroid) {
        status = await Permission.photos.request();
      } else {
        status = await Permission.photos.request();
      }
    }

    return status.isGranted;
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'This app needs access to your camera/gallery to pick images. '
          'Please enable it in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openAppSettings(); // Opens phone settings
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}
