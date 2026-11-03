import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Picks images and copies them into the app documents directory, so the
/// stored path stays valid offline (picker cache files can be purged).
class ImageStorage {
  final ImagePicker _picker;

  ImageStorage({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  /// Returns the local path of the saved image, or `null` if cancelled.
  Future<String?> pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return save(picked);
  }

  Future<String> save(XFile file) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'images'));
    await dir.create(recursive: true);
    final target = p.join(
      dir.path,
      '${const Uuid().v4()}${p.extension(file.path)}',
    );
    await file.saveTo(target);
    return target;
  }
}
