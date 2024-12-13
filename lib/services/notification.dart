import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Sends a notification to a specific user or group
  Future<void> sendNotification({
    required String recipientId,
    required String recipientType, // e.g., 'company', 'student', 'university'
    required String title,
    required String message,
    Map<String, dynamic>? additionalData, // Optional extra data
  }) async {
    try {
      // Save the notification to the recipient's notifications collection
      await _firestore
          .collection(recipientType)
          .doc(recipientId)
          .collection('notifications')
          .add({
        'title': title,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        ...?additionalData, // Spread additional data if provided
      });
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  /// Sends a notification when a student applies for an internship
  Future<void> notifyApplication({
    required String internshipId,
    required String studentId,
    required String internshipTitle,
  }) async {
    try {
      // Update the internship with the application
      await _firestore.collection('internships').doc(internshipId).update({
        'applications': FieldValue.arrayUnion([studentId]),
      });

      // Send a notification to the student
      await _firestore
          .collection('messages')
          .doc(studentId)
          .collection('studentMessages')
          .add({
        'title': 'Application Submitted',
        'message': 'You have successfully applied for the internship: $internshipTitle',
        'sender': 'System',
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error notifying application: $e');
    }
  }

  /// Sends a notification when a student withdraws their application
  Future<void> notifyWithdrawal({
    required String internshipId,
    required String studentId,
    required String internshipTitle,
  }) async {
    try {
      // Update the internship by removing the application
      await _firestore.collection('internships').doc(internshipId).update({
        'applications': FieldValue.arrayRemove([studentId]),
      });

      // Send a notification to the student
      await _firestore
          .collection('messages')
          .doc(studentId)
          .collection('studentMessages')
          .add({
        'title': 'Application Withdrawn',
        'message': 'You have successfully withdrawn your application for the internship: $internshipTitle',
        'sender': 'System',
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error notifying withdrawal: $e');
    }
  }

  /// Listens for changes to a specific status
  Stream<List<Map<String, dynamic>>> listenForStatusChanges(String collectionName) {
    return _firestore.collection(collectionName).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data();
      }).toList();
    });
  }
}
