import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String targetId;
  final String type;
  final bool read;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.targetId,
    required this.type,
    required this.read,
    required this.payload,
    required this.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      targetId: data['targetId'] ?? '',
      type: data['type'] ?? '',
      read: data['read'] ?? false,
      payload: data['payload'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'targetId': targetId,
      'type': type,
      'read': read,
      'payload': payload,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
