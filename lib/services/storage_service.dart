import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage() {
    return _picker.pickImage(source: ImageSource.gallery, imageQuality: 82);
  }

  Future<List<XFile>> pickImages({int limit = 5}) async {
    return _picker.pickMultiImage(imageQuality: 82);
  }

  Future<String> uploadBytes({
    required Uint8List bytes,
    required String path,
    String contentType = 'image/jpeg',
  }) async {
    final ref = _storage.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  Future<String> uploadPickedImage({
    required XFile image,
    required String path,
  }) async {
    return uploadBytes(bytes: await image.readAsBytes(), path: path);
  }

  Future<List<String>> uploadPickedImages({
    required List<XFile> images,
    required String directory,
  }) async {
    final urls = <String>[];
    for (final image in images) {
      final safeName = image.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      urls.add(
        await uploadPickedImage(
          image: image,
          path: '$directory/${DateTime.now().microsecondsSinceEpoch}_$safeName',
        ),
      );
    }
    return urls;
  }
}
