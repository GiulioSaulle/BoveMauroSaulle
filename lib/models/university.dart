import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class University {
  late String uid;
  late String name;
  late String email;
  late String webpage;
  late String location;
  late List<String> students;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  University({
    required this.uid,
    required this.name,
    required this.email,
    required this.webpage,
    required this.location,
    required this.students,
  });

  //create a University object from Firestore document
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


  //fetches and creates a University instance from Firestore
  //method to create a new university
  static Future<String?> createUniversity({
    required String name,
    required String email,
    required String password,
    String? location,
    String? webpage,
  }) async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      //create user with Firebase Authentication
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      //load user
      User? user = userCredential.user;
      if (user == null) {
        throw Exception("User creation failed");
      }

      //save university details in Firestore
      await firestore.collection('university').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'webpage': webpage ?? 'Unknown',
        'location': location ?? 'Unknown',
        'students': [],
      });

      //no error
      return null;
    } on FirebaseAuthException catch (e) {
      //auth error
      return e.message ?? "Authentication error occurred.";
    } catch (e) {
      //generic error
      return "An unexpected error occurred: $e";
    }
  }

  //update Firestore with local data
  //example usage: await university.updateFirestore({'webpage': 'newwebpage.com'});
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

  //fetches and creates a University instance corresponding to the id passed as param
  static Future<University> fetchUniversity(String uid) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('university').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("University document does not exist!");
      }

      Map<String, dynamic> data = snapshot.data()!;
      return University(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        location: data['location'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        students: List<String>.from(data['studentIds'] ?? []),
      );
    } catch (e) {
      throw Exception("Error fetching university data: $e");
    }
  }

  //get university by name field
  static Future<University> getUniversityByName(String name) async {
    try {
      //find university by name
      QuerySnapshot<Map<String, dynamic>> querySnapshot = await FirebaseFirestore.instance
          .collection('university')
          .where('name', isEqualTo: name)
          .limit(1)
          .get();

      //check if empty
      if (querySnapshot.docs.isEmpty) {
        throw Exception("University document does not exist!");
      }
      //only keep the first one
      DocumentSnapshot<Map<String, dynamic>> doc = querySnapshot.docs.first;

      //build object by doc
      Map<String, dynamic> data = doc.data()!;
      return University(
        uid: doc.id,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        location: data['location'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        students: List<String>.from(data['students'] ?? []),
      );
    } catch (e) {
      throw Exception("Error fetching university data: $e");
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

  //method to clear university data locally
  void clearData() {
    name = '';
    email = '';
    webpage = '';
    location = '';
    students = [];
    print("University data cleared");
  }
}
