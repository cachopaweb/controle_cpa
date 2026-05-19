import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:controle_cpa/shared/models/operator.dart';
import 'package:controle_cpa/shared/models/app.dart';
import 'package:controle_cpa/shared/models/app_version.dart';
import 'package:controle_cpa/shared/models/session.dart';
import 'package:controle_cpa/shared/models/event.dart';
import 'package:controle_cpa/shared/models/notification_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== OPERATORS ==========

  Future<void> createOperator(Operator operator) async {
    await _firestore
        .collection('operators')
        .doc(operator.id)
        .set(operator.toFirestore());
  }

  Future<Operator?> getOperator(String id) async {
    final doc = await _firestore.collection('operators').doc(id).get();
    return doc.exists ? Operator.fromFirestore(doc) : null;
  }

  Stream<Operator?> watchOperator(String id) {
    return _firestore
        .collection('operators')
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Operator.fromFirestore(doc) : null);
  }

  Stream<List<Operator>> watchAllOperators() {
    return _firestore
        .collection('operators')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Operator.fromFirestore(doc)).toList(),
        );
  }

  Future<void> updateOperator(Operator operator) async {
    await _firestore
        .collection('operators')
        .doc(operator.id)
        .update(operator.toFirestore());
  }

  // ========== APPS ==========

  Future<void> createApp(App app) async {
    await _firestore.collection('apps').doc(app.id).set(app.toFirestore());
  }

  Future<App?> getApp(String id) async {
    final doc = await _firestore.collection('apps').doc(id).get();
    return doc.exists ? App.fromFirestore(doc) : null;
  }

  Stream<List<App>> watchAppsByOperator(String operatorId) {
    return _firestore
        .collection('apps')
        .where('operatorId', isEqualTo: operatorId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => App.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<App>> watchAllApps() {
    return _firestore
        .collection('apps')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => App.fromFirestore(doc)).toList(),
        );
  }

  Future<void> updateApp(App app) async {
    await _firestore.collection('apps').doc(app.id).update(app.toFirestore());
  }

  // ========== APP VERSIONS ==========

  Future<void> createAppVersion(AppVersion version) async {
    await _firestore
        .collection('apps')
        .doc(version.appId)
        .collection('versions')
        .doc(version.id)
        .set(version.toFirestore());
  }

  Future<List<AppVersion>> getAppVersions(String appId) async {
    final snapshot = await _firestore
        .collection('apps')
        .doc(appId)
        .collection('versions')
        .orderBy('releaseDate', descending: true)
        .get();
    return snapshot.docs.map((doc) => AppVersion.fromFirestore(doc)).toList();
  }

  // ========== SESSIONS ==========

  Future<void> createSession(Session session) async {
    await _firestore
        .collection('sessions')
        .doc(session.id)
        .set(session.toFirestore());
  }

  Stream<List<Session>> watchSessionsByOperator(String operatorId) {
    return _firestore
        .collection('sessions')
        .where('operatorId', isEqualTo: operatorId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Session.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<Session>> watchAllSessions() {
    return _firestore
        .collection('sessions')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Session.fromFirestore(doc)).toList(),
        );
  }

  Future<void> updateSession(Session session) async {
    await _firestore
        .collection('sessions')
        .doc(session.id)
        .update(session.toFirestore());
  }

  // ========== EVENTS ==========

  Future<void> createEvent(Event event) async {
    await _firestore
        .collection('events')
        .doc(event.id)
        .set(event.toFirestore());
  }

  Stream<List<Event>> watchEventsBySession(String sessionId) {
    return _firestore
        .collection('events')
        .where('sessionId', isEqualTo: sessionId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList(),
        );
  }

  // ========== NOTIFICATIONS ==========

  Future<void> createNotification(NotificationModel notification) async {
    await _firestore
        .collection('notifications')
        .doc(notification.id)
        .set(notification.toFirestore());
  }

  Stream<List<NotificationModel>> watchNotificationsByUser(String userId) {
    return _firestore
        .collection('notifications')
        .where('targetId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'read': true,
    });
  }

  // ========== AUDIT LOGS ==========

  Future<void> createAuditLog({
    required String actorId,
    required String action,
    required String targetRef,
    required Map<String, dynamic> details,
  }) async {
    await _firestore.collection('auditLogs').add({
      'actorId': actorId,
      'action': action,
      'targetRef': targetRef,
      'details': details,
      'createdAt': DateTime.now(),
    });
  }
}
