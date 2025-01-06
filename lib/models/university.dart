import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class University {
  late String uid;
  late String name;
  late String email;
  late String webpage;
  late String location; // Location as a string
  late List<String> students; // List of student IDs

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  University({
    required this.uid,
    required this.name,
    required this.email,
    required this.webpage,
    required this.location,
    required this.students,
  });

  // Create a University object from Firestore document
  factory University.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    Map<String, dynamic> data = doc.data()!;
    return University(
      uid: doc.id,
      name: data['name'] ?? 'Unknown',
      email: data['email'] ?? 'Unknown',
      webpage: data['webpage'] ?? 'Unknown',
      location: data['location'] ?? 'Unknown',
      students: List<String>.from(data['students'] ?? []),
    );
  }

  // Create a local instance of university
  static Future<University> createUniversity() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("University not authenticated");
    }

    String uid = user.uid;

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('university').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("University document does not exist!");
      }

      // Parse the Firestore data to create a University object
      return University.fromDocument(snapshot);
    } catch (e) {
      throw Exception("Error fetching university data: $e");
    }
  }

  // Update Firestore with local data
  // Example usage: await university.updateFirestore({'webpage': 'newwebpage.com'});
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('university').doc(uid).update(updatedData);

      // Update local instance fields if present in updatedData
      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
      if (updatedData.containsKey('webpage')) {
        webpage = updatedData['webpage'];
      }
      if (updatedData.containsKey('location')) {
        location = updatedData['location'];
      }
      if (updatedData.containsKey('students')) {
        students = List<String>.from(updatedData['students']);
      }
    } catch (e) {
      throw Exception("Error updating university data: $e");
    }
  }

  //used to fetch the notification that are not yet read
  Stream<QuerySnapshot> getUnreadMessagesStream(String universityId) {
    return _firestore
        .collection('messages')
        .doc(universityId)
        .collection('application')
        .where('isRead', isEqualTo: false)
        .snapshots();
  }

  //fetch the notification from db
  Stream<QuerySnapshot> getMessagesStream(String universityId) {
    return _firestore
        .collection('messages')
        .doc(universityId)
        .collection('application')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  //mark as read a message (update the field on db)
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _firestore
          .collection('messages')
          .doc(uid)
          .collection('application')
          .doc(messageId)
          .update({'isRead': true});
      print("Message $messageId marked as read.");
    } catch (e) {
      print("Error marking message as read: $e");
      throw Exception("Could not mark message as read.");
    }
  }



  // Method to clear university data locally
  void clearData() {
    name = '';
    email = '';
    webpage = '';
    location = '';
    students = [];
    print("University data cleared");
  }
}
