import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //send a notification to a company
  Future<void> sendNotificationToCompany({
    required String collection,
    required String companyId,
    required String title,
    required String message,
    required String sender,
  }) async {
    try {
      await _firestore
          .collection('messages')
          .doc(companyId)
          .collection(collection)
          .add({
        'title': title,
        'message': message,
        'sender': sender,
        'isRead': false,
        'timestamp': Timestamp.now(),
      });
      print('Notification sent to company: $companyId');
    } catch (e) {
      throw Exception('Failed to send notification to company');
    }
  }

  //send a notification to student
  Future<void> sendNotificationToStudent({
    required String studentId,
    required String title,
    required String message,
    required String sender,
  }) async {
    try {
      await _firestore
          .collection('messages')
          .doc(studentId)
          .collection('application')
          .add({
        'title': title,
        'message': message,
        'sender': sender,
        'isRead': false,
        'timestamp': Timestamp.now(),
      });
      print('Notification sent to student: $studentId');
    } catch (e) {
      throw Exception('Failed to send notification to student');
    }
  }

  //sends a notification when a student applies for an internship
  Future<void> notifyApplication({
    required String internshipId,
    required String studentId,
    required String internshipTitle,
  }) async {
    try {
      //retrieve student info
      DocumentSnapshot studentSnapshot = await FirebaseFirestore.instance
          .collection('student')
          .doc(studentId)
          .get();

      //retrieve company info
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
        await sendNotificationToStudent(
          studentId: studentId,
          title: 'Application Submitted',
          message: 'You have successfully applied for the internship: $internshipTitle',
          sender: companyName,
        );

        //send notification to company
        await sendNotificationToCompany(
          companyId: companyId,
          collection: 'application',
          title: 'New Application Received',
          message: 'A student has applied for the internship: $internshipTitle',
          sender: studentName,
        );
      }
    } catch (e) {
      print('Error notifying application: $e');
    }
  }

  //sends a notification when a student withdraws their application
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

      //retrieve company info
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
            .collection('application')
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


  //listens for changes to a specific status
  Stream<List<Map<String, dynamic>>> listenForStatusChanges(String collectionName) {
    return _firestore.collection(collectionName).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data();
      }).toList();
    });
  }

  //send an invitation to the student for an internship
  Future<void> sendInvitation({
    required String studentId,
    required String internshipId,
    required String internshipTitle,
    required String companyId,
  }) async {
    try {
      //fetch student details
      DocumentSnapshot studentSnapshot = await _firestore
          .collection('student')
          .doc(studentId)
          .get();

      //case student snapshot is not present
      if (studentSnapshot.exists) {
        String studentName = '${studentSnapshot['name']} ${studentSnapshot['surname']}';

        //send a notification to the student
        await _firestore
            .collection('messages')
            .doc(studentId)
            .collection('invitations')
            .add({
          'title': 'Internship Invitation',
          'message': 'You have been invited to the internship: $internshipTitle',
          'sender': companyId,
          'isRead': false,
          'timestamp': FieldValue.serverTimestamp(),
        });

        print('Invitation sent to $studentName for internship: $internshipTitle');
      } else {
        print('Student not found for ID: $studentId');
      }
    } catch (e) {
      throw Exception('Failed to send invitation');
    }
  }

  //clear all messages of the user
  Future<void> clearMessages({
    required String userId,
    required String collection,
  }) async {
    try {
      final messages = await _firestore
          .collection('messages')
          .doc(userId)
          .collection(collection)
          .get();

      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      print('All messages cleared for user: $userId in collection: $collection');
    } catch (e) {
      throw Exception('Failed to clear messages');
    }
  }

  //fetch matched internships for a student
  Future<List<Map<String, dynamic>>> fetchMatchedInternships(String studentId) async {
    try {
      //retrieve match
      DocumentSnapshot matchSnapshot = await _firestore.collection('match').doc(studentId).get();

      //existence check
      if (!matchSnapshot.exists) {
        print('No matches found for student: $studentId');
        return [];
      }

      //extract internships
      List<dynamic> internshipIds = matchSnapshot['matches'];

      //fetch details on internships
      QuerySnapshot internshipsSnapshot = await _firestore
          .collection('internships')
          .where(FieldPath.documentId, whereIn: internshipIds)
          .get();

      return internshipsSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error fetching matched internships for student: $e');
      throw Exception('Failed to fetch matched internships');
    }
  }

  //fetch matched students for a company
  Future<List<Map<String, dynamic>>> fetchStudentsForInternship(String internshipId) async {
    try {
      // 1. Recupera i documenti di match per l'internship specificato
      QuerySnapshot<Map<String, dynamic>> matchSnapshots = await FirebaseFirestore.instance
          .collection('match')
          .where('matches', arrayContains: internshipId)
          .get();

      if (matchSnapshots.docs.isEmpty) {
        print('No students found for internship: $internshipId');
        return [];
      }

      // 2. Estrai gli ID degli studenti associati
      List<String> studentIds = matchSnapshots.docs.map((doc) => doc.id).toList();

      // 3. Recupera i dettagli degli studenti utilizzando gli ID
      QuerySnapshot<Map<String, dynamic>> studentSnapshots = await FirebaseFirestore.instance
          .collection('student')
          .where(FieldPath.documentId, whereIn: studentIds)
          .get();

      // 4. Restituisci i dati degli studenti
      return studentSnapshots.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error fetching students for internship: $e');
      throw Exception('Failed to fetch students for internship.');
    }
  }

  //retrieve the company ids in match
  Future<List<String>> getMatchedInternships(String companyId) async {
    try {
      // Recupera gli ID degli internship della company
      DocumentSnapshot<Map<String, dynamic>> companySnapshot =
      await _firestore.collection('company').doc(companyId).get();

      if (!companySnapshot.exists) {
        print('Company not found: $companyId');
        return [];
      }

      List<String> internshipIds = List<String>.from(companySnapshot.data()?['internshipIds'] ?? []);

      if (internshipIds.isEmpty) {
        print('No internships associated with company: $companyId');
        return [];
      }

      // Cerca gli internship con status `CVcollection` tra quelli della company
      QuerySnapshot<Map<String, dynamic>> internshipsSnapshot = await _firestore
          .collection('internships')
          .where(FieldPath.documentId, whereIn: internshipIds)
          .where('status', isEqualTo: 'CVcollection')
          .get();

      if (internshipsSnapshot.docs.isEmpty) {
        print('No internships in CVcollection status found for company.');
        return [];
      }

      // Ritorna gli ID degli internship filtrati
      return internshipsSnapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      print('Error fetching matched internships: $e');
      return [];
    }
  }



}



