import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Future<String> saveLocalImage(String imagePath) async {
  final uuid = Uuid();
  final directory = await getApplicationCacheDirectory();
  final imageFolder= Directory('${directory.path}/appImages');
  if (!await imageFolder.exists()) {
    await imageFolder.create(recursive: true);
  }
  final fileName = '${uuid.v4()}${p.extension(imagePath)}';
  final newPath = '${imageFolder.path}/$fileName';

  final sourceFile = File(imagePath);
  await sourceFile.copy(newPath);

  return newPath;
}