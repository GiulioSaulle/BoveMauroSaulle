import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/services/firestore_service.dart';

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
  late String location;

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
    required this.location,
  });

  //creates a Student object from a Firestore document snapshot
  factory Student.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    Map<String, dynamic> data = doc.data()!;
    return Student(
      //use the document ID as the UID
      uid: doc.id,
      name: data['name'] ?? 'Unknown',
      surname: data['surname'] ?? 'Unknown',
      email: data['email'] ?? 'Unknown',
      cv: data['cv'] ??
          {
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
      location: data['location'] ?? '',
    );
  }

  //fetches and creates a Student instance from Firestore
  //method to create a new student
  static Future<String?> createStudent({
    required String name,
    required String surname,
    required String email,
    required String password,
    required String university,
    String? location,
  }) async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      // Create user with Firebase Authentication
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user == null) {
        throw Exception("User creation failed");
      }

      //save student details in Firestore
      await firestore.collection('student').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'surname': surname,
        'email': email,
        'university': university,
        'cv': {
          'experience': <String>{},
          'skills': <String>{},
          'attitudes': <String>{},
          'curriculum': '',
        },
        'enrollmentYear': 'Unknown',
        'phone': 'Unknown',
        'bio': 'Unknown',
        'location': location,
      });

      //fetch the university id from the name
      QuerySnapshot universityQuery = await firestore.collection('university').where('name', isEqualTo: university).get();

      //check this exists
      if (universityQuery.docs.isEmpty) {
        throw Exception("University not found");
      }

      //take the first (and the only) id of the university
      DocumentSnapshot universityDoc = universityQuery.docs.first;

      //add student to university's students field
      await firestore.collection('university').doc(universityDoc.id).update({'students': FieldValue.arrayUnion([user.uid]),});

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

  //get a list of universities
  static Stream<List<String>> getUniversities() {
    return FirebaseFirestore.instance
        .collection('university')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc['name'].toString()).toList());
  }

  //update Firestore with local data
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
      if (updatedData.containsKey('location')) {
        location = updatedData['location'];
      }
    } catch (e) {
      throw Exception("Error updating student data: $e");
    }
  }

  //fetches and creates a Student instance corresponding to the user id passed as param
  static Future<Student> fetchStudent(String uid) async {

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').doc(uid).get();

      //documentSnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance.collection('student').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("Student document does not exist!");
      }

      Map<String, dynamic> data = snapshot.data()!;
      return Student(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        surname: data['surname'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        university: data['university'] ?? 'Unknown',
        //actually these are not used, but is good to have them in case of future implementation
        cv: Map<String, dynamic>.from(data['cv'] ?? []),
        enrollmentYear: data['enrollmentYear'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        phone: data['phone'] ?? 'Unknown',
        bio: data['bio'] ?? 'Unknown',
        location: data['location'] ?? '',
      );
    } catch (e) {
      throw Exception("Error fetching student data: $e");
    }
  }

  //add an experience to the CV
  Future<void> addExperience(String experience) async {
    try {
      cv['experience'] = Set<String>.from(cv['experience'] ?? {})..add(experience);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding experience: $e");
    }
  }

  //add a skill to the CV
  Future<void> addSkill(String skill) async {
    try {
      cv['skills'] = Set<String>.from(cv['skills'] ?? {})..add(skill);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding skill: $e");
    }
  }

  //add an attitude to the CV
  Future<void> addAttitude(String attitude) async {
    try {
      cv['attitudes'] = Set<String>.from(cv['attitudes'] ?? {})..add(attitude);
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error adding attitude: $e");
    }
  }

  //update the curriculum in Base64 format
  Future<void> updateCurriculum(String base64Curriculum) async {
    try {
      cv['curriculum'] = base64Curriculum;
      await updateFirestore({'cv': cv});
    } catch (e) {
      throw Exception("Error updating curriculum: $e");
    }
  }

  //fetches a student by a specific field and its value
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

  //fetch the notification from db
  Stream<QuerySnapshot> getInvitationsStream(String studentId) {
    return _firestore
        .collection('messages')
        .doc(studentId)
        .collection('invitations')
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

  //mark as read a message (update the field on db)
  Future<void> getCurrentEvaluation(String messageId) async {
    try {

    } catch (e) {
      print("Error marking message as read: $e");
      throw Exception("Could not mark message as read.");
    }
  }



  //clear all data locally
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
