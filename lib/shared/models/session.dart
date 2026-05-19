import 'package:cloud_firestore/cloud_firestore.dart';

class Session {
  final String id;
  final String appId;
  final String operatorId;
  final SessionState state;
  final Map<String, dynamic> metrics;
  final DateTime startedAt;
  final DateTime? endedAt;

  Session({
    required this.id,
    required this.appId,
    required this.operatorId,
    required this.state,
    required this.metrics,
    required this.startedAt,
    this.endedAt,
  });

  factory Session.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Session(
      id: doc.id,
      appId: data['appId'] ?? '',
      operatorId: data['operatorId'] ?? '',
      state: SessionState.values.byName(data['state'] ?? 'running'),
      metrics: data['metrics'] ?? {},
      startedAt: (data['startedAt'] as Timestamp).toDate(),
      endedAt: data['endedAt'] != null
          ? (data['endedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'appId': appId,
      'operatorId': operatorId,
      'state': state.name,
      'metrics': metrics,
      'startedAt': Timestamp.fromDate(startedAt),
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
    };
  }
}

enum SessionState { running, paused, completed, failed }
