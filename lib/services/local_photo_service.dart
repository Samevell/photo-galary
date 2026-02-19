import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/photo.dart';

class LocalPhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<Photo?> pickAndSavePhoto() async {
    final XFile? file =
    await _picker.pickImage(source: ImageSource.gallery);

    if (file == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final saved = await File(file.path)
        .copy('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');

    return Photo(
      id: saved.path,
      imageUrl: saved.path,
      author: 'You',
      isLocal: true,
    );
  }

  Future<void> deletePhoto(Photo photo) async {
    final file = File(photo.imageUrl);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
