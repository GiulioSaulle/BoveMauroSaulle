import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Student {
  late String uid;
  late String name;
  late String surname;
  late String email;
  late Map<String, dynamic> cv;
  late String enrollmentYear;
  late String webpage;
  late String university;
  late String phone;
  late String bio;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Student({
    required this.uid,
    required this.name,
    required this.surname,
    required this.email,
    required this.cv,
    required this.enrollmentYear,
    required this.webpage,
    required this.university,
    required this.phone,
    required this.bio,
  });

  // Creates a Student object from a Firestore document snapshot
  factory Student.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    Map<String, dynamic> data = doc.data()!;
    return Student(
      uid: doc.id, // Use the document ID as the UID
      name: data['name'] ?? 'Unknown',
      surname: data['surname'] ?? 'Unknown',
      email: data['email'] ?? 'Unknown',
      cv: data['cv'] ?? {
        'experience': <String>{},
        'skills': <String>{},
        'attitudes': <String>{},
        'curriculum': '',
      }, // Default values for CV
      enrollmentYear: data['enrollmentYear'] ?? '',
      webpage: data['linkToWebpage'] ?? '',
      university: data['university'] ?? '',
      phone: data['phone'] ?? '',
      bio: data['bio'] ?? '',
    );
  }

  // Create local instance of student
  static Future<Student> createStudent() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not authenticated");
    }

    String uid = user.uid;

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("Student document does not exist!");
      }

      Map<String, dynamic> data = snapshot.data()!;
      return Student(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        surname: data['surname'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        cv: data['cv'] ?? {
          'experience': <String>{},
          'skills': <String>{},
          'attitudes': <String>{},
          'curriculum': '',
        },
        enrollmentYear: data['enrollmentYear'] ?? '',
        webpage: data['linkToWebpage'] ?? '',
        university: data['university'] ?? '',
        phone: data['phone'] ?? '',
        bio: data['bio'] ?? '',
      );
    } catch (e) {
      throw Exception("Error fetching student data: $e");
    }
  }

  // Update Firestore with local data
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('student').doc(uid).update(updatedData);

      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('surname')) {
        surname = updatedData['surname'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
      if (updatedData.containsKey('cv')) {
        cv = updatedData['cv'];
      }
      if (updatedData.containsKey('enrollmentYear')) {
        enrollmentYear = updatedData['enrollmentYear'];
      }
      if (updatedData.containsKey('linkToWebpage')) {
        webpage = updatedData['linkToWebpage'];
      }
      if (updatedData.containsKey('university')) {
        university = updatedData['university'];
      }
      if (updatedData.containsKey('phone')) {
        phone = updatedData['phone'];
      }
      if (updatedData.containsKey('bio')) {
        bio = updatedData['bio'];
      }
    } catch (e) {
      throw Exception("Error updating student data: $e");
    }
  }

  // Add an experience to the CV
  Future<void> addExperience(String experience) async {
    try {
      cv['experience'] = Set<String>.from(cv['experience'] ?? {})..add(experience);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding experience: $e");
    }
  }

  // Add a skill to the CV
  Future<void> addSkill(String skill) async {
    try {
      cv['skills'] = Set<String>.from(cv['skills'] ?? {})..add(skill);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding skill: $e");
    }
  }

  // Add an attitude to the CV
  Future<void> addAttitude(String attitude) async {
    try {
      cv['attitudes'] = Set<String>.from(cv['attitudes'] ?? {})..add(attitude);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding attitude: $e");
    }
  }

  // Update the curriculum in Base64 format
  Future<void> updateCurriculum(String base64Curriculum) async {
    try {
      cv['curriculum'] = base64Curriculum;
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error updating curriculum: $e");
    }
  }

  // Fetches a student by a specific field and its value
  static Future<Student> getStudentByField(String fieldName, dynamic value) async {
    try {
      QuerySnapshot<Map<String, dynamic>> querySnapshot = await FirebaseFirestore.instance
          .collection('student')
          .where(fieldName, isEqualTo: value)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("No student found with $fieldName equal to $value");
      }

      DocumentSnapshot<Map<String, dynamic>> doc = querySnapshot.docs.first;
      return Student.fromDocument(doc);
    } catch (e) {
      throw Exception("Error fetching student by field: $e");
    }
  }

  //fetch the notification that are not yet read
  Stream<QuerySnapshot> getUnreadMessagesStream(String studentId) {
    return _firestore
        .collection('messages')
        .doc(studentId)
        .collection('application')
        .where('isRead', isEqualTo: false)
        .snapshots();
  }

  //fetch the notification from db
  Stream<QuerySnapshot> getMessagesStream(String studentId) {
    return _firestore
        .collection('messages')
        .doc(studentId)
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

  // Clear all data locally
  void clearData() {
    name = '';
    surname = '';
    email = '';
    enrollmentYear = '';
    webpage = '';
    university = '';
    phone = '';
    bio = '';
    cv = {
      'experience': <String>{},
      'skills': <String>{},
      'attitudes': <String>{},
      'curriculum': '',
    };
    print("Student data cleared");
  }
}
