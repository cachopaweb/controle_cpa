import 'package:cloud_firestore/cloud_firestore.dart';

class Operator {
  final String id;
  final String name;
  final String email;
  final String contact;
  final OperatorStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Operator({
    required this.id,
    required this.name,
    required this.email,
    required this.contact,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Operator.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Operator(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      contact: data['contact'] ?? '',
      status: OperatorStatus.values.byName(data['status'] ?? 'active'),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'contact': contact,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

enum OperatorStatus { active, inactive, suspended }
