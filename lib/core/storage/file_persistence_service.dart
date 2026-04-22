import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class FilePersistenceService {
  static final FilePersistenceService _instance =
      FilePersistenceService._internal();
  factory FilePersistenceService() => _instance;
  FilePersistenceService._internal();

  /// Persists a temporary file to the application documents directory.
  /// Returns the persistent File object.
  Future<File> persistImage(File tempFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'persisted_images'));

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName =
          'pool_${DateTime.now().millisecondsSinceEpoch}${p.extension(tempFile.path)}';
      final persistentPath = p.join(imagesDir.path, fileName);

      // Copy the file to the persistent location
      return await tempFile.copy(persistentPath);
    } catch (e) {
      return tempFile; // Fallback to original if copy fails
    }
  }

  /// Deletes a persisted image.
  Future<void> deleteImage(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Silently ignore errors during deletion
    }
  }
}
