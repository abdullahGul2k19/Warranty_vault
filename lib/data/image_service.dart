import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  /// Returns the saved file path, or null if the user cancelled.
  /// Throws if the camera/gallery fails or permission is denied.
  static Future<String?> pickAndSave(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(path.join(dir.path, 'receipts'));
    if (!await folder.exists()) await folder.create(recursive: true);
    final name = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final dest = path.join(folder.path, name);
    await File(picked.path).copy(dest);
    return dest;
  }

  static Future<void> deleteFile(String? filePath) async {
    if (filePath == null) return;
    try {
      final f = File(filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
