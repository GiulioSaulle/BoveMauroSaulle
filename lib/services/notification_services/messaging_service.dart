import 'package:firebase_messaging/firebase_messaging.dart';

/// Abstract class defining Firebase Messaging-related methods.
abstract class MessagingService {
  Future<String?> getToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Future<void> deleteToken();
}

/// Concrete implementation of FirebaseMessaging.
class FirebaseMessagingService implements MessagingService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  Future<String?> getToken() async {
    try {
      final String? token = await _firebaseMessaging.getToken();
      print("Retrieved FCM Token: $token");
      return token;
    } catch (e) {
      print("Error retrieving FCM token: $e");
      rethrow;
    }
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print("Subscribed to topic: $topic");
    } catch (e) {
      print("Error subscribing to topic '$topic': $e");
      rethrow;
    }
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print("Unsubscribed from topic: $topic");
    } catch (e) {
      print("Error unsubscribing from topic '$topic': $e");
      rethrow;
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      print("FCM token deleted successfully.");
    } catch (e) {
      print("Error deleting FCM token: $e");
      rethrow;
    }
  }
}
