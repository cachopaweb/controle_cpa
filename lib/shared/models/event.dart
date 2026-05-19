import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String sessionId;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  Event({
    required this.id,
    required this.sessionId,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  factory Event.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Event(
      id: doc.id,
      sessionId: data['sessionId'] ?? '',
      type: data['type'] ?? '',
      payload: data['payload'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sessionId': sessionId,
      'type': type,
      'payload': payload,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
