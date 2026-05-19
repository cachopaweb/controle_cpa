import 'package:cloud_firestore/cloud_firestore.dart';

class AppVersion {
  final String id;
  final String appId;
  final String version;
  final String changelog;
  final String storagePath;
  final DateTime releaseDate;
  final String uploadedBy;

  AppVersion({
    required this.id,
    required this.appId,
    required this.version,
    required this.changelog,
    required this.storagePath,
    required this.releaseDate,
    required this.uploadedBy,
  });

  factory AppVersion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppVersion(
      id: doc.id,
      appId: data['appId'] ?? '',
      version: data['version'] ?? '',
      changelog: data['changelog'] ?? '',
      storagePath: data['storagePath'] ?? '',
      releaseDate: (data['releaseDate'] as Timestamp).toDate(),
      uploadedBy: data['uploadedBy'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'appId': appId,
      'version': version,
      'changelog': changelog,
      'storagePath': storagePath,
      'releaseDate': Timestamp.fromDate(releaseDate),
      'uploadedBy': uploadedBy,
    };
  }
}
