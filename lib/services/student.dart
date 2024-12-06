import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Student {
  late String uid;
  late String name;
  late String email;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Student({
    required this.uid,
    required this.name,
    required this.email
  });

  //Create local instance of student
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

      // Parse the Firestore data to create a Student object
      Map<String, dynamic> data = snapshot.data()!;
      return Student(
        uid: uid,
        //if not specified mark as unknown
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
      );
    } catch (e) {
      throw Exception("Error fetching student data: $e");
    }
  }

  // done to update firestore with local data, by mapping it to the corresponding input
  // WARNING: this is field specific!
  // example of usage:     await student.updateFirestore({'email': 'newemail@example.com'});
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('student').doc(uid).update(updatedData);

      // Update local instance fields if present in updatedData
      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
    } catch (e) {
      throw Exception("Error updating student data: $e");
    }
  }


  // Method to clear student data locally
  void clearData() {
    name = '';
    email = '';
    print("Student data cleared");
  }
}

