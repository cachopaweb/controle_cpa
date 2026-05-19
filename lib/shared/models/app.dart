import 'package:cloud_firestore/cloud_firestore.dart';

class App {
  final String id;
  final String operatorId;
  final String title;
  final String description;
  final String currentVersionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AppStatus status;
  final String? imageUrl;

  App({
    required this.id,
    required this.operatorId,
    required this.title,
    required this.description,
    required this.currentVersionId,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    this.imageUrl,
  });

  factory App.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return App(
      id: doc.id,
      operatorId: data['operatorId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      currentVersionId: data['currentVersionId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      status: AppStatus.values.byName(data['status'] ?? 'draft'),
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'operatorId': operatorId,
      'title': title,
      'description': description,
      'currentVersionId': currentVersionId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'status': status.name,
      'imageUrl': imageUrl,
    };
  }
}

enum AppStatus { draft, published, archived }
