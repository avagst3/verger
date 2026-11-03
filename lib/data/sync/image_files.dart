import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Maps server image ids to local files. `ImageStorage` names picked images
/// `<uuid>.<ext>` in `<documents>/images`, so the id is the file name; an
/// image downloaded from the server is stored as `<documents>/images/<uuid>`.
class ImageFiles {
  final Future<Directory> Function() _documents;

  ImageFiles({Future<Directory> Function()? documents})
    : _documents = documents ?? getApplicationDocumentsDirectory;

  /// Server id of a local image path, `null` if the file is not app-managed.
  static String? idOf(String? path) {
    if (path == null) return null;
    final id = p.basenameWithoutExtension(path);
    return _uuid.hasMatch(id) ? id.toLowerCase() : null;
  }

  Future<Directory> directory() async {
    final dir = Directory(p.join((await _documents()).path, 'images'));
    await dir.create(recursive: true);
    return dir;
  }

  /// Resolves image ids to local paths for one sync run (lists the folder
  /// once): an existing `<id>.<ext>` file, else `<dir>/<id>`, where a
  /// download will put it.
  Future<String Function(String id)> resolver() async {
    final dir = await directory();
    final existing = <String, String>{};
    await for (final entity in dir.list()) {
      if (entity is File) {
        existing[p.basenameWithoutExtension(entity.path).toLowerCase()] =
            entity.path;
      }
    }
    return (id) => existing[id.toLowerCase()] ?? p.join(dir.path, id);
  }
}
