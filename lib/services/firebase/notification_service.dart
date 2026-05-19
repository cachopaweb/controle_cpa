import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:controle_cpa/services/firebase/firestore_service.dart';
import 'package:controle_cpa/shared/models/notification_model.dart';
import 'package:uuid/uuid.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirestoreService _firestore = FirestoreService();

  /// Initialize FCM
  Future<void> initializeNotifications() async {
    try {
      // Request user permission for notifications
      await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // Get device token
      final token = await _messaging.getToken();
      print('Device FCM Token: $token');

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Message received in foreground: ${message.notification?.title}');
        // Handle in-app notification display here
      });

      // Handle background message taps
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('Message opened: ${message.notification?.title}');
        // Handle navigation on notification tap
      });
    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  /// Send notification (called from admin)
  Future<void> sendNotification({
    required String targetUserId,
    required String type,
    required String title,
    required String message,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final notification = NotificationModel(
        id: const Uuid().v4(),
        targetId: targetUserId,
        type: type,
        read: false,
        payload: {'title': title, 'message': message, ...payload},
        createdAt: DateTime.now(),
      );

      await _firestore.createNotification(notification);
    } catch (e) {
      print('Error sending notification: $e');
      rethrow;
    }
  }

  /// Subscribe to topic (for broadcasts)
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic: $e');
      rethrow;
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic: $e');
      rethrow;
    }
  }
}
