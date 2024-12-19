import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //sends a notification when a student applies for an internship
  Future<void> notifyApplication({
    required String internshipId,
    required String studentId,
    required String internshipTitle,
  }) async {
    try {
      // Retrieve student info
      DocumentSnapshot studentSnapshot = await FirebaseFirestore.instance
          .collection('student')
          .doc(studentId)
          .get();

      // Retrieve company info
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('company')
          .where('internshipIds', arrayContains: internshipId)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        String companyId = querySnapshot.docs.first.id;
        String companyName = querySnapshot.docs.first['name'] ?? 'Unknown Company';
        String studentName = studentSnapshot.exists
            ? '${studentSnapshot['name']} ${studentSnapshot['surname']}'
            : 'Unknown Student';

        //send notification to student
      await _firestore
          .collection('messages')
          .doc(studentId)
          .collection('application')
          .add({
        'title': 'Application Submitted',
        'message': 'You have successfully applied for the internship: $internshipTitle',
        'sender': companyName,
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
      });

        // Send notification to company
        await FirebaseFirestore.instance
            .collection('messages')
            .doc(companyId)
            .collection('companyMessages')
            .add({
          'title': 'New Application Received',
          'message': 'A student has applied for the internship: $internshipTitle',
          'sender': studentName,
          'isRead': false,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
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
      // Retrieve student info
      DocumentSnapshot studentSnapshot = await FirebaseFirestore.instance
          .collection('student')
          .doc(studentId)
          .get();

      // Retrieve company info
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('company')
          .where('internshipIds', arrayContains: internshipId)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        String companyId = querySnapshot.docs.first.id;
        String companyName = querySnapshot.docs.first['name'] ?? 'Unknown Company';
        String studentName = studentSnapshot.exists
            ? '${studentSnapshot['name']} ${studentSnapshot['surname']}'
            : 'Unknown Student';

        // Send a notification to the student
      await _firestore
          .collection('messages')
          .doc(studentId)
          .collection('application')
          .add({
        'title': 'Application Withdrawn',
        'message': 'You have successfully withdrawn your application for the internship: $internshipTitle',
        'sender': companyName,
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
      });

        // Send notification to company
        await FirebaseFirestore.instance
            .collection('messages')
            .doc(companyId)
            .collection('companyMessages')
            .add({
          'title': 'Application Withdrawn',
          'message': 'A student has retired from the internship: $internshipTitle',
          'sender': studentName,
          'isRead': false,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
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
