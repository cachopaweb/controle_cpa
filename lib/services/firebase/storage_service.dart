import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload app file to Firebase Storage
  Future<String> uploadApp({
    required String appId,
    required String version,
    required File file,
  }) async {
    try {
      final fileName = file.path.split('/').last;
      final ref = _storage.ref().child('apps/$appId/$version/$fileName');

      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading app: $e');
      rethrow;
    }
  }

  /// Upload app image/thumbnail
  Future<String> uploadAppImage({
    required String appId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('apps/$appId/image.png');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading app image: $e');
      rethrow;
    }
  }

  /// Get download URL for app
  Future<String> getAppDownloadUrl(String path) async {
    try {
      return await _storage.ref(path).getDownloadURL();
    } catch (e) {
      print('Error getting download URL: $e');
      rethrow;
    }
  }

  /// Delete app file
  Future<void> deleteApp(String path) async {
    try {
      await _storage.ref(path).delete();
    } catch (e) {
      print('Error deleting app: $e');
      rethrow;
    }
  }
}
